-- B2 — Catalog (BACKEND.md §3.2, B2): services, events, FAQs, inventory,
-- print options, earn rules, rewards. Read by everyone (guests browse too);
-- written by officers. Content is seeded by the next migration.
-- Additive changes only from here on (CLAUDE.md rule 8).

-- ---------------------------------------------------------------------------
-- Enums — values match the Dart enum names exactly (parsed by name).
-- ---------------------------------------------------------------------------
create type public.status_type as enum ('positive', 'attention', 'unavailable', 'informational');
create type public.inventory_kind as enum ('items', 'slots', 'application', 'links');
create type public.inventory_item_group as enum ('item', 'material', 'slot');
create type public.inventory_action as enum (
  'borrow', 'request', 'reserve',
  'reservePrintingSlot', 'reserveBindingSlot', 'reserveTutoringSlot',
  'joinQueue', 'notifyMe', 'requestSupport', 'receive', 'access'
);
create type public.inventory_link_action as enum ('submit', 'referral', 'track');
create type public.print_option_kind as enum ('paper', 'quality', 'arrangement', 'color', 'pages');

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

-- Display copy only. Colours, photos and in-app routes stay client-side,
-- keyed by id (lib/content/service_styles.dart).
create table public.services (
  id          text primary key check (id ~ '^[a-zA-Z][a-zA-Z0-9-]*$'),
  name        text not null,
  description text not null,
  sort        int  not null default 0,
  is_active   boolean not null default true,
  updated_at  timestamptz not null default now()
);

create table public.events (
  id           text primary key check (id ~ '^[a-z0-9-]+$'),
  badge        text not null,
  name         text not null,
  description  text not null,
  -- Display text as written by officers ("August 20, 2026", "Time TBA").
  date_label   text not null,
  time_label   text not null default 'Time TBA',
  location     text not null default 'Location TBA',
  -- For ordering/filtering; optional because some events have no fixed time.
  starts_at    timestamptz,
  -- Bundled asset path for seeded events; uploaded images come later.
  image_asset  text,
  sort         int not null default 0,
  is_published boolean not null default true,
  updated_at   timestamptz not null default now()
);

create table public.faqs (
  id           text primary key check (id ~ '^[a-z0-9-]+$'),
  question     text not null,
  answer       text not null,
  sort         int not null default 0,
  is_published boolean not null default true,
  updated_at   timestamptz not null default now()
);

create table public.inventory_categories (
  id                   text primary key check (id ~ '^[a-z0-9-]+$'),
  name                 text not null,
  icon                 text not null,
  kind                 public.inventory_kind not null,
  blurb                text not null,
  donated              boolean not null default false,
  status_label         text not null,
  status_type          public.status_type not null,
  -- Single headline entry for slot/application categories.
  summary_title        text,
  summary_status_label text,
  summary_status_type  public.status_type,
  summary_sub          text,
  summary_action       public.inventory_action,
  summary_info         text,
  sort                 int not null default 0,
  is_active            boolean not null default true,
  updated_at           timestamptz not null default now(),
  check ((summary_title is null) = (summary_action is null))
);

create table public.inventory_items (
  id              uuid primary key default gen_random_uuid(),
  category_id     text not null references public.inventory_categories (id) on delete cascade,
  item_group      public.inventory_item_group not null default 'item',
  name            text not null,
  -- Explicit subtitle; when null and stock is tracked, derived ("Available: 2 of 4").
  sub             text,
  action          public.inventory_action not null,
  info            text not null default '',
  next_available  text,
  queue_note      text,
  stock_total     int check (stock_total >= 0),
  stock_available int check (stock_available >= 0),
  -- Explicit status; when null it's derived from stock (see view below).
  status_label    text,
  status_type     public.status_type,
  sort            int not null default 0,
  is_active       boolean not null default true,
  updated_at      timestamptz not null default now(),
  unique (category_id, name),
  check (stock_total is null or stock_available is null or stock_available <= stock_total),
  check ((status_label is null) = (status_type is null)),
  check (status_label is not null or stock_available is not null)
);

create index inventory_items_category_idx on public.inventory_items (category_id, item_group, sort);

create table public.inventory_links (
  id          uuid primary key default gen_random_uuid(),
  category_id text not null references public.inventory_categories (id) on delete cascade,
  label       text not null,
  sub         text not null,
  action      public.inventory_link_action not null,
  sort        int not null default 0
);

-- Free Printing options and prices. The server recomputes totals in B3.
create table public.print_options (
  id         uuid primary key default gen_random_uuid(),
  kind       public.print_option_kind not null,
  name       text not null,
  size       text,                 -- paper only, e.g. 8.5×13
  rate       numeric(6, 2),        -- paper only: base price per page (₱)
  price_add  numeric(6, 2) not null default 0,  -- modifiers: added to the rate
  sort       int not null default 0,
  is_active  boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (kind, name),
  check ((kind = 'paper') = (rate is not null))
);

create table public.earn_rules (
  id        text primary key,
  name      text not null,
  points    int  not null check (points > 0),
  sort      int  not null default 0,
  is_active boolean not null default true
);

create table public.rewards (
  id          text primary key,
  name        text not null,
  cost_points int  not null check (cost_points > 0),
  stock       int  check (stock >= 0),  -- null = unlimited
  sort        int  not null default 0,
  is_active   boolean not null default true
);

-- updated_at maintenance
create trigger services_touch     before update on public.services             for each row execute function public.touch_updated_at();
create trigger events_touch       before update on public.events               for each row execute function public.touch_updated_at();
create trigger faqs_touch         before update on public.faqs                 for each row execute function public.touch_updated_at();
create trigger inv_cat_touch      before update on public.inventory_categories for each row execute function public.touch_updated_at();
create trigger inv_items_touch    before update on public.inventory_items      for each row execute function public.touch_updated_at();
create trigger print_opts_touch   before update on public.print_options        for each row execute function public.touch_updated_at();

-- ---------------------------------------------------------------------------
-- Derived display status. Low-stock threshold (3) must match
-- lib/content/stock.dart.
-- ---------------------------------------------------------------------------
create view public.inventory_items_display
with (security_invoker = true) as
select
  i.id, i.category_id, i.item_group, i.name, i.action, i.info,
  i.next_available, i.queue_note, i.stock_total, i.stock_available, i.sort,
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
  ) as display_status_type
from public.inventory_items i
where i.is_active;

-- ---------------------------------------------------------------------------
-- RLS: everyone reads active/published rows; officers read all and write.
-- ---------------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array['services', 'events', 'faqs', 'inventory_categories', 'inventory_items',
                           'inventory_links', 'print_options', 'earn_rules', 'rewards']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke insert, update, delete on public.%I from anon', t);
    execute format(
      'create policy "%1$s: officers write" on public.%1$I for all to authenticated
         using (public.is_officer()) with check (public.is_officer())', t);
  end loop;
end;
$$;

create policy "services: read active" on public.services for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "events: read published" on public.events for select to anon, authenticated
  using (is_published or public.is_officer());
create policy "faqs: read published" on public.faqs for select to anon, authenticated
  using (is_published or public.is_officer());
create policy "inventory_categories: read active" on public.inventory_categories for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "inventory_items: read active" on public.inventory_items for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "inventory_links: read" on public.inventory_links for select to anon, authenticated
  using (true);
create policy "print_options: read active" on public.print_options for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "earn_rules: read active" on public.earn_rules for select to anon, authenticated
  using (is_active or public.is_officer());
create policy "rewards: read active" on public.rewards for select to anon, authenticated
  using (is_active or public.is_officer());

grant select on public.inventory_items_display to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Realtime: stock changes reach open apps within seconds (B2 exit criterion).
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table public.inventory_items, public.inventory_categories;
