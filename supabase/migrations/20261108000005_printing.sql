-- B3 — Printing end to end (BACKEND.md §3.2–3.4, B3).
--
-- One `requests` table for every service (printing is the first kind to use
-- it), with `print_jobs` for print details, an audit trail in
-- `request_events`, a daily queue per service in `queue_counters`, and the
-- append-only `points_ledger`.
--
-- Students never write these tables directly: every change goes through an
-- RPC below (CLAUDE.md rule 3 — the server decides price, queue number,
-- reference code, status and points). Additive changes only from here on
-- (CLAUDE.md rule 8).

-- ---------------------------------------------------------------------------
-- Enums (full lists from BACKEND.md §3.1 so later phases only add rows)
-- ---------------------------------------------------------------------------
create type public.request_kind as enum (
  'printing', 'supply_grant', 'supply_borrow', 'hygiene', 'reviewer',
  'binding', 'tutoring', 'contest_support', 'drrm', 'wifi', 'other'
);
create type public.request_status as enum (
  'submitted', 'approved', 'rejected', 'queued', 'in_progress', 'ready', 'completed', 'cancelled'
);
create type public.ledger_reason as enum ('request_completed', 'referral', 'signup', 'redemption', 'adjustment');

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create sequence public.request_ref_seq;

-- "TXN-0001"; widens past 9999 instead of truncating.
create function public.next_request_ref()
returns text
language sql
volatile
set search_path = ''
as $$
  select 'TXN-' || lpad(n::text, greatest(4, length(n::text)), '0')
  from (select nextval('public.request_ref_seq') as n) s;
$$;

create table public.requests (
  id              uuid primary key default gen_random_uuid(),
  ref_code        text not null unique default public.next_request_ref(),
  user_id         uuid not null references public.profiles (id) on delete cascade,
  service_id      text not null references public.services (id),
  kind            public.request_kind not null,
  status          public.request_status not null,
  -- Daily queue position per service (Asia/Manila day). Null for kinds
  -- that don't queue.
  queue_day       date,
  queue_number    int check (queue_number > 0),
  pickup_location text,
  notes           text,
  rated           boolean not null default false,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  ready_at        timestamptz,
  completed_at    timestamptz,
  cancelled_at    timestamptz,
  unique (service_id, queue_day, queue_number)
);
create index requests_user_created_idx on public.requests (user_id, created_at desc);
create index requests_queue_idx on public.requests (service_id, status, queue_day, queue_number);
create trigger requests_touch before update on public.requests
  for each row execute function public.touch_updated_at();

create table public.print_jobs (
  request_id  uuid primary key references public.requests (id) on delete cascade,
  -- Storage object in bucket `print-files`: "<user_id>/<random>/<file name>".
  file_path   text not null,
  file_name   text not null,
  paper       text not null,
  color       text not null,
  quality     text not null,
  arrangement text not null,
  page_range  text,  -- null = all pages
  copies      int  not null check (copies between 1 and 50),
  unit_price  numeric(8, 2) not null,
  total_price numeric(10, 2) not null
);

create table public.request_events (
  id          bigint generated always as identity primary key,
  request_id  uuid not null references public.requests (id) on delete cascade,
  from_status public.request_status,
  to_status   public.request_status not null,
  actor_id    uuid references public.profiles (id) on delete set null,
  note        text,
  at          timestamptz not null default now()
);
create index request_events_request_idx on public.request_events (request_id, at);

create table public.queue_counters (
  service_id  text not null references public.services (id),
  day         date not null,
  last_issued int  not null default 0,
  now_serving int,
  primary key (service_id, day)
);

create table public.points_ledger (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  delta      int  not null check (delta <> 0),
  reason     public.ledger_reason not null,
  request_id uuid references public.requests (id) on delete set null,
  note       text,
  created_at timestamptz not null default now()
);
create index points_ledger_user_idx on public.points_ledger (user_id, created_at desc);
-- A request earns its completion points once, even if completed twice.
create unique index points_ledger_once_per_request
  on public.points_ledger (request_id) where reason = 'request_completed';

-- ---------------------------------------------------------------------------
-- Row-level security: read own (officers read all); writes only via RPC.
-- ---------------------------------------------------------------------------
alter table public.requests       enable row level security;
alter table public.print_jobs     enable row level security;
alter table public.request_events enable row level security;
alter table public.queue_counters enable row level security;
alter table public.points_ledger  enable row level security;

revoke insert, update, delete on public.requests, public.print_jobs, public.request_events,
  public.queue_counters, public.points_ledger from anon, authenticated;
revoke select on public.requests, public.print_jobs, public.request_events, public.points_ledger from anon;

create policy "requests: read own or officer" on public.requests for select to authenticated
  using (user_id = (select auth.uid()) or public.is_officer());
create policy "print_jobs: read own or officer" on public.print_jobs for select to authenticated
  using (exists (select 1 from public.requests r
                 where r.id = request_id and (r.user_id = (select auth.uid()) or public.is_officer())));
create policy "request_events: read own or officer" on public.request_events for select to authenticated
  using (exists (select 1 from public.requests r
                 where r.id = request_id and (r.user_id = (select auth.uid()) or public.is_officer())));
-- Queue numbers are not personal data; everyone signed in may see "Now Serving".
create policy "queue_counters: read" on public.queue_counters for select to authenticated using (true);
create policy "points_ledger: read own or officer" on public.points_ledger for select to authenticated
  using (user_id = (select auth.uid()) or public.is_officer());

-- ---------------------------------------------------------------------------
-- Storage: private bucket, one folder per student.
-- ---------------------------------------------------------------------------
-- 20 MB and the types the app's file picker offers ("PDF, DOCX, or image ·
-- up to 20MB" on the Printing screen).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('print-files', 'print-files', false, 20971520, array[
  'application/pdf',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'image/jpeg', 'image/png', 'image/gif', 'image/webp'
])
on conflict (id) do nothing;

create policy "print-files: students upload to own folder" on storage.objects for insert to authenticated
  with check (bucket_id = 'print-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "print-files: read own or officer" on storage.objects for select to authenticated
  using (bucket_id = 'print-files'
         and ((storage.foldername(name))[1] = (select auth.uid())::text or public.is_officer()));

-- ---------------------------------------------------------------------------
-- Computed columns (PostgREST: `select=*,queue_ahead,queue_now_serving`)
-- ---------------------------------------------------------------------------

-- How many queued requests for the same service and day are before this one.
-- SECURITY DEFINER because students can't see each other's rows; it only
-- ever returns a count.
create function public.queue_ahead(r public.requests)
returns int
language sql
stable
security definer
set search_path = ''
as $$
  select case when r.status = 'queued' then (
    select count(*)::int from public.requests o
    where o.service_id = r.service_id and o.queue_day = r.queue_day
      and o.status = 'queued' and o.queue_number < r.queue_number
  ) else 0 end;
$$;

create function public.queue_now_serving(r public.requests)
returns int
language sql
stable
set search_path = ''
as $$
  select now_serving from public.queue_counters where service_id = r.service_id and day = r.queue_day;
$$;

-- ---------------------------------------------------------------------------
-- RPCs. Errors are raised with a stable message the app maps to copy.
-- ---------------------------------------------------------------------------

-- submit_print_request — student submits an uploaded file for printing.
--   params : p_file_path (storage path in print-files, must be in the caller's
--            folder and already uploaded), p_file_name, option NAMES as shown
--            in the app (paper, color, quality, arrangement), p_page_range
--            (null = all pages, else e.g. "1-3, 5"), p_copies (1–50)
--   returns: {request_id, ref_code, queue_number, queue_day, total}
--   errors : not_authenticated, invalid_copies, invalid_file_path,
--            file_not_uploaded, invalid_print_option, invalid_page_range,
--            too_many_open_requests
--   price  : unit = max(0.50, paper rate + quality add + color add);
--            total = unit × copies — the same formula as the app's preview
--            (printing_screen.dart `_quote`).
--   first app version: 1.1.0 (B3)
create function public.submit_print_request(
  p_file_path   text,
  p_file_name   text,
  p_paper       text,
  p_color       text,
  p_quality     text,
  p_arrangement text,
  p_page_range  text default null,
  p_copies      int  default 1
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := auth.uid();
  v_day   date := (now() at time zone 'Asia/Manila')::date;
  v_rate  numeric;
  v_qual  numeric;
  v_color numeric;
  v_unit  numeric;
  v_total numeric;
  v_range text := nullif(btrim(p_page_range), '');
  v_num   int;
  v_req   public.requests;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_copies is null or p_copies not between 1 and 50 then
    raise exception 'invalid_copies' using errcode = '22023';
  end if;
  if p_file_path is null or split_part(p_file_path, '/', 1) <> v_uid::text
     or coalesce(btrim(p_file_name), '') = '' then
    raise exception 'invalid_file_path' using errcode = '22023';
  end if;
  if not exists (select 1 from storage.objects where bucket_id = 'print-files' and name = p_file_path) then
    raise exception 'file_not_uploaded' using errcode = '22023';
  end if;

  select rate      into v_rate  from public.print_options where kind = 'paper'   and name = p_paper   and is_active;
  select price_add into v_qual  from public.print_options where kind = 'quality' and name = p_quality and is_active;
  select price_add into v_color from public.print_options where kind = 'color'   and name = p_color   and is_active;
  if v_rate is null or v_qual is null or v_color is null
     or not exists (select 1 from public.print_options
                    where kind = 'arrangement' and name = p_arrangement and is_active) then
    raise exception 'invalid_print_option' using errcode = '22023';
  end if;

  if v_range is not null and v_range !~ '^\s*\d+(\s*-\s*\d+)?(\s*,\s*\d+(\s*-\s*\d+)?)*\s*$' then
    raise exception 'invalid_page_range' using errcode = '22023';
  end if;

  -- Anti-spam: a handful of open print jobs per student is plenty.
  if (select count(*) from public.requests
      where user_id = v_uid and kind = 'printing' and status in ('queued', 'in_progress')) >= 5 then
    raise exception 'too_many_open_requests' using errcode = '22023';
  end if;

  v_unit  := greatest(0.50, v_rate + v_qual + v_color);
  v_total := v_unit * p_copies;

  insert into public.queue_counters (service_id, day, last_issued)
  values ('printing', v_day, 1)
  on conflict (service_id, day) do update set last_issued = public.queue_counters.last_issued + 1
  returning last_issued into v_num;

  insert into public.requests (user_id, service_id, kind, status, queue_day, queue_number, pickup_location)
  values (v_uid, 'printing', 'printing', 'queued', v_day, v_num, 'aCICST Office, 2nd Floor')
  returning * into v_req;

  insert into public.print_jobs (request_id, file_path, file_name, paper, color, quality, arrangement,
                                 page_range, copies, unit_price, total_price)
  values (v_req.id, p_file_path, btrim(p_file_name), p_paper, p_color, p_quality, p_arrangement,
          v_range, p_copies, v_unit, v_total);

  insert into public.request_events (request_id, from_status, to_status, actor_id)
  values (v_req.id, null, 'queued', v_uid);

  return jsonb_build_object(
    'request_id', v_req.id,
    'ref_code', v_req.ref_code,
    'queue_number', v_num,
    'queue_day', v_day,
    'total', v_total
  );
end;
$$;

-- cancel_request — student cancels their own request before work starts
-- (submitted / approved / queued). Officers may cancel any open request.
--   errors : not_authenticated, request_not_found, not_cancellable
--   first app version: 1.1.0 (B3)
create function public.cancel_request(p_request_id uuid)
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
end;
$$;

-- advance_request — officer moves a request one step along its workflow:
--   submitted → approved | rejected,  approved → queued,
--   queued → in_progress → ready → completed
-- Starting work updates the service's "Now Serving"; completion awards the
-- service's earn rule once (D8: printing = flat +5 from earn_rules).
--   errors : not_authenticated, not_officer, request_not_found, invalid_transition
--   first app version: 1.1.0 (B3)
create function public.advance_request(p_request_id uuid, p_to public.request_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := auth.uid();
  v_req    public.requests;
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

  if not ((v_req.status, p_to) in (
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

  if p_to = 'completed' then
    select points into v_points from public.earn_rules where id = v_req.service_id and is_active;
    if v_points is not null then
      insert into public.points_ledger (user_id, delta, reason, request_id)
      values (v_req.user_id, v_points, 'request_completed', v_req.id)
      on conflict (request_id) where reason = 'request_completed' do nothing;
    end if;
  end if;
end;
$$;

-- my_points_summary — the caller's balance and Rewards-screen stats.
--   returns: {balance, lifetime, redeemed, completed_requests}
--   first app version: 1.1.0 (B3)
create function public.my_points_summary()
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'balance',  coalesce(sum(delta), 0),
    'lifetime', coalesce(sum(delta) filter (where delta > 0), 0),
    'redeemed', coalesce(-sum(delta) filter (where reason = 'redemption'), 0),
    'completed_requests', (select count(*) from public.requests
                           where user_id = (select auth.uid()) and status = 'completed')
  )
  from public.points_ledger
  where user_id = (select auth.uid());
$$;

revoke execute on function public.submit_print_request(text, text, text, text, text, text, text, int) from public, anon;
revoke execute on function public.cancel_request(uuid) from public, anon;
revoke execute on function public.advance_request(uuid, public.request_status) from public, anon;
revoke execute on function public.my_points_summary() from public, anon;
revoke execute on function public.next_request_ref() from public, anon, authenticated;
grant execute on function public.submit_print_request(text, text, text, text, text, text, text, int) to authenticated;
grant execute on function public.cancel_request(uuid) to authenticated;
grant execute on function public.advance_request(uuid, public.request_status) to authenticated;
grant execute on function public.my_points_summary() to authenticated;

-- ---------------------------------------------------------------------------
-- Realtime: students see their own rows change (RLS applies), officers see
-- all; queue_counters drives "Now Serving" / "N ahead".
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table public.requests, public.queue_counters;
