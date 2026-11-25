-- B4 (part 1) — Item requests: School Supplies (granting + borrowing),
-- Hygiene, Reviewer Hub carts and the Inventory "Borrow" / "Request" buttons
-- (BACKEND.md B4).
--
-- The request screens and the Inventory screen now read the SAME
-- `inventory_items` rows (the prototype kept two inconsistent copies — B2
-- open item). Stock is reserved when a student submits, given back on
-- cancel / reject, and given back for borrowed items when they are returned.
--
-- Additive only (CLAUDE.md rule 8): new columns, a new table, a new RPC.
-- `cancel_request` / `advance_request` keep their signatures and their
-- printing behaviour; they only learn the item-request steps.

-- ---------------------------------------------------------------------------
-- Catalog: what can be requested, and how
-- ---------------------------------------------------------------------------

-- Null = items in this category can't be requested in the app.
alter table public.inventory_categories
  add column request_kind public.request_kind,
  add column service_id   text references public.services (id);

alter table public.inventory_items
  -- Borrowed (comes back, stock returns on return) vs given away.
  add column is_loan      boolean not null default false,
  -- Icon key on the School Supplies / Hygiene / Reviewer Hub request lists
  -- (lib/screens/resource_request/icons.dart). Null = not on those lists.
  add column request_icon text;

-- Requests from categories without a service (WiFi, Globe SIM, Donation
-- Drive) have no service row; they show their category name instead.
-- Relaxing NOT NULL is safe for old installs (they fall back to "Request").
alter table public.requests
  alter column service_id drop not null,
  add column category_id text references public.inventory_categories (id);

-- The items in one request. Name and loan flag are copied at submit time so
-- a later catalog edit can't change what was asked for or what must return.
create table public.request_items (
  request_id uuid not null references public.requests (id) on delete cascade,
  item_id    uuid not null references public.inventory_items (id),
  name       text not null,
  qty        int  not null check (qty between 1 and 10),
  is_loan    boolean not null,
  -- False for items without tracked stock (nothing to give back).
  reserved   boolean not null,
  primary key (request_id, item_id)
);
create index request_items_item_idx on public.request_items (item_id);

alter table public.request_items enable row level security;
revoke insert, update, delete on public.request_items from anon, authenticated;
revoke select on public.request_items from anon;
create policy "request_items: read own or officer" on public.request_items for select to authenticated
  using (exists (select 1 from public.requests r
                 where r.id = request_id and (r.user_id = (select auth.uid()) or public.is_officer())));

-- ---------------------------------------------------------------------------
-- Seed: reconcile the request screens with the inventory
-- ---------------------------------------------------------------------------
update public.inventory_categories c
set request_kind = v.kind::public.request_kind, service_id = v.service
from (values
  ('supplies-granting', 'supply_grant',  'schoolSupplies'),
  ('borrowing',         'supply_borrow', 'schoolSupplies'),
  ('hygiene-granting',  'hygiene',       'hygiene'),
  ('hygiene',           'hygiene',       'hygiene'),
  ('reviewer',          'reviewer',      'reviewerHub'),
  ('drrm',              'drrm',          'drrm'),
  ('binding',           'binding',       null),
  ('wifi',              'wifi',          null),
  ('sim',               'other',         null),
  ('donation',          'other',         null)
) as v (id, kind, service)
where c.id = v.id;

update public.inventory_items set is_loan = true
where category_id = 'borrowing' or (category_id = 'wifi' and name = 'Pocket WiFi Unit');

-- Icons from the prototype's request lists (ssGrantingItems / ssBorrowingItems
-- / hgItems — INDEX.HTML ~line 2351, 2536). Borrowing uses the inventory's
-- names and stock; the request list's older copy is dropped.
update public.inventory_items i
set request_icon = v.icon
from (values
  ('supplies-granting', 'Ballpen', 'pen'),
  ('supplies-granting', 'Pencil', 'pen'),
  ('supplies-granting', 'Notebook', 'book'),
  ('supplies-granting', 'Folder', 'folder'),
  ('supplies-granting', 'Envelope', 'envelope'),
  ('supplies-granting', 'Glue', 'droplet'),
  ('supplies-granting', 'Scissors', 'scissors'),
  ('supplies-granting', 'Correction Tape', 'tape'),
  ('supplies-granting', 'Index Cards', 'cards'),
  ('borrowing', 'Scientific Calculator', 'calculator'),
  ('borrowing', 'Ruler Set', 'ruler'),
  ('borrowing', 'Drafting / Drawing Tools', 'compass'),
  ('borrowing', 'Extra Bag', 'bag'),
  ('borrowing', 'Umbrella', 'umbrella'),
  ('borrowing', 'Charger / Cable', 'plug'),
  ('borrowing', 'Stapler', 'stapler'),
  ('hygiene-granting', 'Sanitary Napkins', 'pad'),
  ('hygiene-granting', 'Soap', 'soap'),
  ('hygiene-granting', 'Alcohol / Sanitizer', 'droplet'),
  ('hygiene-granting', 'Tissue / Wet Wipes', 'tissue'),
  ('hygiene-granting', 'Face Masks', 'mask'),
  ('hygiene-granting', 'Toothbrush & Toothpaste', 'toothbrush')
) as v (category_id, name, icon)
where i.category_id = v.category_id and i.name = v.name;

-- Reviewer Hub's request list (rhItems, INDEX.HTML ~line 2697) had no
-- inventory rows at all; they join the Reviewer Hub category next to the
-- existing titles (which stay "Access" — still a stub, CLAUDE.md rule 1).
-- The lecture-access item is given, not lent, so in Inventory it's "Request".
insert into public.inventory_items
  (category_id, item_group, name, action, info, stock_total, stock_available, is_loan, request_icon, sort)
values
  ('reviewer', 'item', 'Subject Reviewers', 'borrow', 'Printed subject reviewers compiled by past batches. Return within the week.', 12, 12, true, 'book', 10),
  ('reviewer', 'item', 'Past Exams', 'borrow', 'Printed past exam sets with answer keys. Return within the week.', 8, 8, true, 'examdoc', 11),
  ('reviewer', 'item', 'Study Guides', 'borrow', 'Topic study guides for major subjects. Return within the week.', 6, 6, true, 'openbook', 12),
  ('reviewer', 'item', 'Reference Materials', 'borrow', 'Reference books and handbooks from the CICS shelf. Return within the week.', 4, 4, true, 'libraryshelf', 13),
  ('reviewer', 'item', 'Modules', 'notifyMe', 'Printed course modules. Being reprinted.', 4, 0, true, 'stackedfiles', 14),
  ('reviewer', 'item', 'Recorded Lecture Access Codes / Links', 'request', 'An access code or link to recorded lectures, sent once approved.', 3, 3, false, 'playcircle', 15);

-- ---------------------------------------------------------------------------
-- Display view: the button follows the stock. Columns are only appended.
-- ---------------------------------------------------------------------------
create or replace view public.inventory_items_display
with (security_invoker = true) as
select
  i.id, i.category_id, i.item_group, i.name,
  -- Out of stock → "Notify Me"; back in stock → Borrow / Request again.
  case
    when i.action in ('borrow', 'request', 'receive') and i.stock_available = 0 then 'notifyMe'
    when i.action = 'notifyMe' and i.stock_available > 0 then
      case when i.is_loan then 'borrow' else 'request' end
    else i.action::text
  end::public.inventory_action as action,
  i.info, i.next_available, i.queue_note, i.stock_total, i.stock_available, i.sort,
  coalesce(
    i.sub,
    case when i.stock_total is not null then format('Available: %s of %s', i.stock_available, i.stock_total)
         else format('Available: %s left', i.stock_available) end
  ) as display_sub,
  coalesce(
    i.status_label,
    case when i.stock_available = 0 then 'OUT OF STOCK' else i.stock_available || ' LEFT' end
  ) as display_status_label,
  coalesce(
    i.status_type,
    case when i.stock_available = 0 then 'unavailable'
         when i.stock_available <= 3 then 'attention'
         else 'positive' end::public.status_type
  ) as display_status_type,
  i.is_loan,
  i.request_icon
from public.inventory_items i
where i.is_active;

-- ---------------------------------------------------------------------------
-- RPCs
-- ---------------------------------------------------------------------------

-- Gives back the stock a request reserved. With p_loans_only, only borrowed
-- items (a return); otherwise everything (cancel / reject).
create function public.release_request_stock(p_request_id uuid, p_loans_only boolean)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.inventory_items i
  set stock_available = least(coalesce(i.stock_total, i.stock_available + ri.qty), i.stock_available + ri.qty)
  from public.request_items ri
  where ri.request_id = p_request_id and ri.item_id = i.id and ri.reserved
    and i.stock_available is not null
    and (not p_loans_only or ri.is_loan);
$$;
revoke execute on function public.release_request_stock(uuid, boolean) from public, anon, authenticated;

-- create_request — student requests items from one inventory category.
--   params : p_items — [{"item_id": uuid, "qty": 1–10}, …], 1–10 lines, all
--            from the same category
--   returns: {request_id, ref_code, status}
--   errors : not_authenticated, invalid_items, not_requestable,
--            out_of_stock (DETAIL = item name), too_many_open_requests
--   stock  : reserved here, atomically — of two students racing for the
--            last unit exactly one succeeds (the row lock makes the second
--            re-check `stock_available >= qty` and fail).
--   first app version: 1.2.0 (B4)
create function public.create_request(p_items jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid      uuid := auth.uid();
  v_category text;
  v_kind     public.request_kind;
  v_service  text;
  v_req      public.requests;
  v_line     record;
  v_item     public.inventory_items;
  v_reserved boolean;
  v_ok       boolean;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) not between 1 and 10 then
    raise exception 'invalid_items' using errcode = '22023';
  end if;

  -- Validate every line before touching stock.
  begin
    if exists (
      select 1 from jsonb_array_elements(p_items) e
      where (e->>'qty')::int is null or (e->>'qty')::int not between 1 and 10
         or (e->>'item_id')::uuid is null
    ) or (select count(distinct (e->>'item_id')::uuid) from jsonb_array_elements(p_items) e)
         <> jsonb_array_length(p_items) then
      raise exception 'invalid_items' using errcode = '22023';
    end if;
  exception when invalid_text_representation then
    raise exception 'invalid_items' using errcode = '22023';
  end;

  select min(i.category_id), count(distinct i.category_id) = 1 and count(*) = jsonb_array_length(p_items)
  into v_category, v_ok
  from jsonb_array_elements(p_items) e
  join public.inventory_items i on i.id = (e->>'item_id')::uuid and i.is_active;
  if not coalesce(v_ok, false) then
    raise exception 'invalid_items' using errcode = '22023';
  end if;

  select c.request_kind, c.service_id into v_kind, v_service
  from public.inventory_categories c where c.id = v_category and c.is_active;
  if v_kind is null or exists (
    select 1 from jsonb_array_elements(p_items) e
    join public.inventory_items i on i.id = (e->>'item_id')::uuid
    -- Slots are reserved, not requested (B4 part 2); "Access" stays a stub;
    -- "Notify Me" only means "out of stock right now" when stock is tracked.
    where i.item_group = 'slot'
       or not (i.action in ('borrow', 'request')
               or (i.action = 'notifyMe' and i.stock_available is not null))
  ) then
    raise exception 'not_requestable' using errcode = '22023';
  end if;

  -- Anti-hoarding: a few open item requests per student is plenty.
  if (select count(*) from public.requests
      where user_id = v_uid and kind <> 'printing'
        and status in ('submitted', 'approved', 'ready', 'in_progress')) >= 5 then
    raise exception 'too_many_open_requests' using errcode = '22023';
  end if;

  insert into public.requests (user_id, service_id, category_id, kind, status, pickup_location)
  values (v_uid, v_service, v_category, v_kind, 'submitted', 'CICS Help Desk')
  returning * into v_req;

  -- Fixed order (by id) so two multi-item requests can't deadlock.
  for v_line in
    select (e->>'item_id')::uuid as item_id, (e->>'qty')::int as qty
    from jsonb_array_elements(p_items) e
    order by 1
  loop
    update public.inventory_items
    set stock_available = stock_available - v_line.qty
    where id = v_line.item_id and stock_available >= v_line.qty
    returning * into v_item;
    v_reserved := found;
    if not v_reserved then
      select * into v_item from public.inventory_items where id = v_line.item_id;
      -- Untracked stock (e.g. "Printed on request") never runs out.
      if v_item.stock_available is not null then
        raise exception 'out_of_stock' using errcode = '22023', detail = v_item.name;
      end if;
    end if;
    insert into public.request_items (request_id, item_id, name, qty, is_loan, reserved)
    values (v_req.id, v_line.item_id, v_item.name, v_line.qty, v_item.is_loan, v_reserved);
  end loop;

  insert into public.request_events (request_id, from_status, to_status, actor_id)
  values (v_req.id, null, 'submitted', v_uid);

  return jsonb_build_object('request_id', v_req.id, 'ref_code', v_req.ref_code, 'status', v_req.status);
end;
$$;

-- cancel_request — unchanged rules (B3); now also gives back reserved stock.
-- A borrowed item still out with the student (in_progress) is not given
-- back: it isn't on the shelf.
--   first app version: 1.1.0 (B3); stock release 1.2.0 (B4)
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
end;
$$;

-- advance_request — officer moves a request one step along its workflow.
--   printing (B3, unchanged): submitted → approved | rejected,
--     approved → queued, queued → in_progress → ready → completed
--   item requests (B4): submitted → ready | rejected, then
--     given items:    ready → completed           (picked up)
--     borrowed items: ready → in_progress          (picked up, on loan)
--                     in_progress → completed      (returned — stock back)
--   Rejecting gives back all reserved stock. Completion awards the earn
--   rule of the service (or category) once.
--   errors : not_authenticated, not_officer, request_not_found, invalid_transition
--   first app version: 1.1.0 (B3); item steps 1.2.0 (B4)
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

  if v_items then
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

revoke execute on function public.create_request(jsonb) from public, anon;
grant execute on function public.create_request(jsonb) to authenticated;

-- Realtime: officers see new items' rows arrive with the request.
alter publication supabase_realtime add table public.request_items;
