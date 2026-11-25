-- B4 (part 2) — Slot reservations (printing, binding, tutoring) and
-- "Notify Me" / "Join Queue" watches (BACKEND.md B4).
--
-- Officers create slots (Studio until the B5 console). A reservation is a
-- `requests` row in status `approved` ("reserved") pointing at its slot; the
-- desk completes it when the student shows up, or either side cancels it,
-- which frees the place. Watches are recorded now; the notification itself
-- fires from them in B7.
--
-- Additive only (CLAUDE.md rule 8).

-- ---------------------------------------------------------------------------
-- Slots
-- ---------------------------------------------------------------------------
create table public.slots (
  id          uuid primary key default gen_random_uuid(),
  category_id text not null references public.inventory_categories (id) on delete cascade,
  -- A tutoring subject (an inventory "slot" row); null = the category's own
  -- slots (Printing Slots, Binding Slots).
  item_id     uuid references public.inventory_items (id) on delete cascade,
  starts_at   timestamptz not null,
  ends_at     timestamptz not null,
  capacity    int not null check (capacity > 0),
  booked      int not null default 0 check (booked >= 0),
  is_active   boolean not null default true,
  check (ends_at > starts_at),
  check (booked <= capacity)
);
create index slots_lookup_idx on public.slots (category_id, item_id, starts_at);

alter table public.slots enable row level security;
revoke insert, update, delete on public.slots from anon;
-- Availability isn't personal; everyone may see it (like inventory).
create policy "slots: read active" on public.slots for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "slots: officers write" on public.slots for all to authenticated
  using (public.is_officer()) with check (public.is_officer());

alter table public.requests add column slot_id uuid references public.slots (id);
create index requests_slot_idx on public.requests (slot_id) where slot_id is not null;

-- Open places and the next opening per category / subject (future slots only).
create view public.slot_availability
with (security_invoker = true) as
select
  category_id,
  item_id,
  coalesce(sum(capacity - booked), 0)::int as open_places,
  min(starts_at) filter (where booked < capacity) as next_open
from public.slots
where is_active and starts_at > now()
group by category_id, item_id;
grant select on public.slot_availability to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Watches ("Notify Me" on out-of-stock items, "Join Queue" on full subjects)
-- ---------------------------------------------------------------------------
create table public.stock_watches (
  user_id     uuid not null references public.profiles (id) on delete cascade,
  item_id     uuid not null references public.inventory_items (id) on delete cascade,
  created_at  timestamptz not null default now(),
  notified_at timestamptz,  -- set by B7 when the notification goes out
  primary key (user_id, item_id)
);
create index stock_watches_item_idx on public.stock_watches (item_id) where notified_at is null;

alter table public.stock_watches enable row level security;
revoke insert, update, delete on public.stock_watches from anon, authenticated;
revoke select on public.stock_watches from anon;
create policy "stock_watches: read own or officer" on public.stock_watches for select to authenticated
  using (user_id = (select auth.uid()) or public.is_officer());

-- ---------------------------------------------------------------------------
-- RPCs
-- ---------------------------------------------------------------------------

-- reserve_slot — student books the earliest open slot.
--   params : p_category_id ('printing' | 'binding' | 'tutoring'),
--            p_item_id (the tutoring subject; null for printing / binding)
--   returns: {request_id, ref_code, starts_at}
--   errors : not_authenticated, not_reservable, already_reserved,
--            no_slots_available
--   race   : the slot row is locked (SKIP LOCKED picks the next one), and
--            `booked <= capacity` is a CHECK — a slot can't be overbooked.
--   first app version: 1.2.0 (B4)
create function public.reserve_slot(p_category_id text, p_item_id uuid default null)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := auth.uid();
  v_slot public.slots;
  v_req  public.requests;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_category_id is null or p_category_id not in ('printing', 'binding', 'tutoring')
     or (p_category_id = 'tutoring') <> (p_item_id is not null) then
    raise exception 'not_reservable' using errcode = '22023';
  end if;

  -- One open reservation per student per service / subject.
  if exists (select 1 from public.requests r join public.slots s on s.id = r.slot_id
             where r.user_id = v_uid and r.status = 'approved'
               and s.category_id = p_category_id and s.item_id is not distinct from p_item_id) then
    raise exception 'already_reserved' using errcode = '22023';
  end if;

  update public.slots s
  set booked = s.booked + 1
  where s.id = (
    select id from public.slots
    where category_id = p_category_id and item_id is not distinct from p_item_id
      and is_active and booked < capacity and starts_at > now()
    order by starts_at
    limit 1
    for update skip locked
  )
  returning * into v_slot;
  if not found then
    raise exception 'no_slots_available' using errcode = '22023';
  end if;

  insert into public.requests (user_id, service_id, category_id, kind, status, slot_id, pickup_location)
  values (
    v_uid,
    case p_category_id when 'printing' then 'printing' when 'tutoring' then 'tutoring' end,
    p_category_id,
    p_category_id::public.request_kind,
    'approved',
    v_slot.id,
    case p_category_id when 'tutoring' then 'CICS Tutoring Area' else 'aCICST Office, 2nd Floor' end
  )
  returning * into v_req;

  insert into public.request_events (request_id, from_status, to_status, actor_id, note)
  values (v_req.id, null, 'approved', v_uid, 'reserved');

  return jsonb_build_object('request_id', v_req.id, 'ref_code', v_req.ref_code, 'starts_at', v_slot.starts_at);
end;
$$;

-- watch_item — "Notify Me" / "Join Queue". Watching again re-arms it.
--   errors : not_authenticated, invalid_items
--   first app version: 1.2.0 (B4)
create function public.watch_item(p_item_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if not exists (select 1 from public.inventory_items where id = p_item_id and is_active) then
    raise exception 'invalid_items' using errcode = '22023';
  end if;
  insert into public.stock_watches (user_id, item_id) values (auth.uid(), p_item_id)
  on conflict (user_id, item_id) do update set created_at = now(), notified_at = null;
end;
$$;

-- cancel_request — B3/B4 rules unchanged; cancelling a reservation frees its
-- place.
--   first app version: 1.1.0 (B3); stock 1.2.0 (B4); slots 1.2.0 (B4)
create or replace function public.cancel_request(p_request_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  v_officer boolean := public.is_officer();
  v_req     public.requests;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;

  select * into v_req from public.requests where id = p_request_id for update;
  if not found or (v_req.user_id <> v_uid and not v_officer) then
    raise exception 'request_not_found' using errcode = 'P0002';
  end if;

  if not (v_req.status in ('submitted', 'approved', 'queued')
          or (v_officer and v_req.status in ('in_progress', 'ready'))) then
    raise exception 'not_cancellable' using errcode = '22023';
  end if;

  update public.requests set status = 'cancelled', cancelled_at = now() where id = v_req.id;
  insert into public.request_events (request_id, from_status, to_status, actor_id)
  values (v_req.id, v_req.status, 'cancelled', v_uid);

  if v_req.status <> 'in_progress' then
    perform public.release_request_stock(v_req.id, false);
  end if;
  if v_req.slot_id is not null then
    update public.slots set booked = greatest(booked - 1, 0) where id = v_req.slot_id;
  end if;
end;
$$;

-- advance_request — adds reservations: approved → completed (the student
-- came). Printing (B3) and item (B4 part 1) steps unchanged.
--   errors : not_authenticated, not_officer, request_not_found, invalid_transition
--   first app version: 1.1.0 (B3); items + slots 1.2.0 (B4)
create or replace function public.advance_request(p_request_id uuid, p_to public.request_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := auth.uid();
  v_req    public.requests;
  v_items  boolean;
  v_loan   boolean;
  v_points int;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if not public.is_officer() then
    raise exception 'not_officer' using errcode = '42501';
  end if;

  select * into v_req from public.requests where id = p_request_id for update;
  if not found then
    raise exception 'request_not_found' using errcode = 'P0002';
  end if;

  select count(*) > 0, coalesce(bool_or(is_loan), false) into v_items, v_loan
  from public.request_items where request_id = v_req.id;

  if v_req.slot_id is not null then
    if (v_req.status, p_to) <> ('approved'::public.request_status, 'completed'::public.request_status) then
      raise exception 'invalid_transition' using errcode = '22023';
    end if;
  elsif v_items then
    if not ((v_req.status, p_to) in (
      ('submitted'::public.request_status, 'ready'::public.request_status),
      ('submitted', 'rejected')
    ) or (v_loan and (v_req.status, p_to) in (
      ('ready'::public.request_status, 'in_progress'::public.request_status),
      ('in_progress', 'completed')
    )) or (not v_loan and (v_req.status, p_to) = ('ready'::public.request_status, 'completed'::public.request_status))) then
      raise exception 'invalid_transition' using errcode = '22023';
    end if;
  elsif not ((v_req.status, p_to) in (
    ('submitted'::public.request_status, 'approved'::public.request_status),
    ('submitted', 'rejected'),
    ('approved', 'queued'),
    ('queued', 'in_progress'),
    ('in_progress', 'ready'),
    ('ready', 'completed')
  )) then
    raise exception 'invalid_transition' using errcode = '22023';
  end if;

  update public.requests
  set status       = p_to,
      ready_at     = case when p_to = 'ready' then now() else ready_at end,
      completed_at = case when p_to = 'completed' then now() else completed_at end
  where id = v_req.id;

  insert into public.request_events (request_id, from_status, to_status, actor_id)
  values (v_req.id, v_req.status, p_to, v_uid);

  if p_to = 'in_progress' and v_req.queue_number is not null then
    update public.queue_counters
    set now_serving = greatest(coalesce(now_serving, 0), v_req.queue_number)
    where service_id = v_req.service_id and day = v_req.queue_day;
  end if;

  if p_to = 'rejected' then
    perform public.release_request_stock(v_req.id, false);
  elsif p_to = 'completed' and v_loan then
    perform public.release_request_stock(v_req.id, true);
  end if;

  if p_to = 'completed' then
    select points into v_points from public.earn_rules
    where id in (v_req.service_id, v_req.category_id) and is_active
    order by id = v_req.service_id desc
    limit 1;
    if v_points is not null then
      insert into public.points_ledger (user_id, delta, reason, request_id)
      values (v_req.user_id, v_points, 'request_completed', v_req.id)
      on conflict (request_id) where reason = 'request_completed' do nothing;
    end if;
  end if;
end;
$$;

revoke execute on function public.reserve_slot(text, uuid) from public, anon;
revoke execute on function public.watch_item(uuid) from public, anon;
grant execute on function public.reserve_slot(text, uuid) to authenticated;
grant execute on function public.watch_item(uuid) to authenticated;

-- Realtime: availability moves live on the Inventory screens.
alter publication supabase_realtime add table public.slots;
