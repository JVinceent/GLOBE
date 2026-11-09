-- B5 (part 2) — one pickup location for everything (BACKEND.md §11 Q5,
-- decided 2026-11-09: "CICSSC Office, Ground Floor, Left Wing").
--
-- The request RPCs (B3/B4) still write their old hard-coded text; rather
-- than re-creating three large functions, a BEFORE INSERT trigger replaces
-- it with `app_config.pickup_location`. Admins change the place in one row
-- (Studio or a later settings screen) without an app or RPC change.
-- Tutoring keeps its own meeting place. Additive only (CLAUDE.md rule 8).

alter table public.app_config
  add column pickup_location text not null default 'CICSSC Office, Ground Floor, Left Wing'
    check (length(trim(pickup_location)) between 3 and 120);

comment on column public.app_config.pickup_location is
  'Where students pick up / return items and printouts. Copied onto each new request.';

create function public.set_request_pickup_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.category_id is distinct from 'tutoring' then
    select c.pickup_location into new.pickup_location from public.app_config c;
  end if;
  return new;
end;
$$;

revoke execute on function public.set_request_pickup_location() from public, anon, authenticated;

create trigger requests_pickup_location
  before insert on public.requests
  for each row execute function public.set_request_pickup_location();

-- Seeded catalog copy said "the CICS help desk"; same place, new name.
update public.inventory_categories
set blurb = replace(replace(blurb, 'the CICS help desk', 'the CICSSC Office'), 'the help desk', 'the CICSSC Office')
where blurb ilike '%help desk%';
update public.inventory_items
set info = replace(replace(info, 'the CICS help desk', 'the CICSSC Office'), 'the help desk', 'the CICSSC Office')
where info ilike '%help desk%';

-- Open requests show the new place too.
update public.requests r
set pickup_location = (select c.pickup_location from public.app_config c)
where r.status in ('submitted', 'approved', 'queued', 'in_progress', 'ready')
  and r.category_id is distinct from 'tutoring';
