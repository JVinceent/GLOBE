-- Officer records in Google Sheets (docs/SHEETS_EXPORT_DESIGN.md): log every
-- stock change, and give the officers' sheet one read-only report function
-- that needs its own key. Additive only (BACKEND.md §3.5).

-- ---------------------------------------------------------------------------
-- stock_log — one row per stock change. No foreign keys and names are copied,
-- so history survives a deleted item or account.
-- ---------------------------------------------------------------------------
create table public.stock_log (
  id               bigint generated always as identity primary key,
  item_id          uuid not null,
  category         text not null,
  item_name        text not null,
  available_before int,
  available_after  int,
  total_before     int,
  total_after      int,
  actor_name       text not null,
  at               timestamptz not null default now()
);

alter table public.stock_log enable row level security;
revoke all on public.stock_log from anon, authenticated;

create function public.log_stock_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old_available int := case when tg_op = 'UPDATE' then old.stock_available end;
  v_old_total     int := case when tg_op = 'UPDATE' then old.stock_total end;
begin
  if new.stock_available is not distinct from v_old_available
     and new.stock_total is not distinct from v_old_total then
    return new;
  end if;

  insert into public.stock_log (
    item_id, category, item_name,
    available_before, available_after, total_before, total_after, actor_name
  )
  values (
    new.id,
    coalesce((select c.name from public.inventory_categories c where c.id = new.category_id), new.category_id),
    new.name,
    v_old_available, new.stock_available, v_old_total, new.stock_total,
    -- No signed-in user means a direct edit in Studio or SQL.
    coalesce((select p.full_name from public.profiles p where p.id = (select auth.uid())), 'Dashboard')
  );
  return new;
end;
$$;

revoke execute on function public.log_stock_change() from public, anon, authenticated;

create trigger on_inventory_stock_change
  after insert or update of stock_available, stock_total on public.inventory_items
  for each row execute function public.log_stock_change();

-- ---------------------------------------------------------------------------
-- export_keys — SHA-256 of each sheet's key. Owner-managed in Studio; delete a
-- row to cut that key off.
-- ---------------------------------------------------------------------------
create table public.export_keys (
  key_hash   text primary key check (length(key_hash) = 64),
  label      text not null,
  created_at timestamptz not null default now()
);

alter table public.export_keys enable row level security;
revoke all on public.export_keys from anon, authenticated;

-- ---------------------------------------------------------------------------
-- audit_export — the whole report. Callable without signing in, because the
-- sheet has no user: the key is the only way in, and it can only read.
-- A request and the stock rows it caused share one transaction time, which is
-- how the reference number is found without changing the request functions.
-- ---------------------------------------------------------------------------
create function public.audit_export(p_key text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  c_zone constant text := 'Asia/Manila';
  c_format constant text := 'YYYY-MM-DD HH24:MI';
begin
  if not exists (
    select 1 from public.export_keys k
    where k.key_hash = encode(sha256(convert_to(p_key, 'utf8')), 'hex')
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  return jsonb_build_object(
    'transactions', coalesce((
      select jsonb_agg(jsonb_build_object(
        'ref', r.ref_code,
        'date', to_char(r.created_at at time zone c_zone, c_format),
        'student', p.full_name,
        'sr_code', p.sr_code,
        'email', u.email,
        'service', s.name,
        'items', coalesce(
          (select format('%s copies, %s, %s', j.copies, j.paper, j.color)
           from public.print_jobs j where j.request_id = r.id),
          (select string_agg(format('%s × %s', i.qty, i.name), ', ' order by i.name)
           from public.request_items i where i.request_id = r.id)
        ),
        'amount', (select j.total_price from public.print_jobs j where j.request_id = r.id),
        'status', r.status,
        'handled_by', (
          select a.full_name
          from public.request_events e
          join public.profiles a on a.id = e.actor_id and a.role in ('officer', 'admin')
          where e.request_id = r.id and e.from_status is not null
          order by e.at desc, e.id desc
          limit 1
        ),
        'updated', to_char(r.updated_at at time zone c_zone, c_format)
      ) order by r.created_at desc, r.ref_code desc)
      from public.requests r
      join public.profiles p on p.id = r.user_id
      join auth.users u on u.id = r.user_id
      join public.services s on s.id = r.service_id
    ), '[]'::jsonb),

    'inventory', coalesce((
      select jsonb_agg(jsonb_build_object(
        'category', c.name,
        'item', i.name,
        'available', i.stock_available,
        'total', i.stock_total,
        'updated', to_char(i.updated_at at time zone c_zone, c_format)
      ) order by c.name, i.name)
      from public.inventory_items i
      join public.inventory_categories c on c.id = i.category_id
      where i.is_active
    ), '[]'::jsonb),

    'stock_history', coalesce((
      select jsonb_agg(jsonb_build_object(
        'date', to_char(l.at at time zone c_zone, c_format),
        'item', l.item_name,
        'before', l.available_before,
        'after', l.available_after,
        'change', l.available_after - l.available_before,
        'total', l.total_after,
        'by', l.actor_name,
        'ref', coalesce(
          (select r.ref_code from public.requests r where r.created_at = l.at limit 1),
          (select r.ref_code from public.request_events e
           join public.requests r on r.id = e.request_id
           where e.at = l.at limit 1)
        )
      ) order by l.at desc, l.id desc)
      from public.stock_log l
    ), '[]'::jsonb)
  );
end;
$$;

revoke execute on function public.audit_export(text) from public;
grant execute on function public.audit_export(text) to anon, authenticated;
