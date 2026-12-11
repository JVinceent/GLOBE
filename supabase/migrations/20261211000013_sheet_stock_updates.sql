-- Officers can correct stock from their Google Sheet
-- (docs/SHEETS_EXPORT_DESIGN.md). Only keys marked can_write may do it, and
-- every change keeps the officer's name and reason. Additive only
-- (BACKEND.md §3.5).

alter table public.export_keys add column can_write boolean not null default false;
alter table public.stock_log add column reason text;

-- Same as 20261211000012, plus the sheet's officer name and reason, passed in
-- transaction-local settings that API callers can't set.
create or replace function public.log_stock_change()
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
    available_before, available_after, total_before, total_after, actor_name, reason
  )
  values (
    new.id,
    coalesce((select c.name from public.inventory_categories c where c.id = new.category_id), new.category_id),
    new.name,
    v_old_available, new.stock_available, v_old_total, new.stock_total,
    -- No signed-in user means the sheet, or a direct edit in Studio or SQL.
    coalesce(
      nullif(current_setting('app.stock_actor', true), ''),
      (select p.full_name from public.profiles p where p.id = (select auth.uid())),
      'Dashboard'
    ),
    nullif(current_setting('app.stock_reason', true), '')
  );
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- sheet_set_stock — one corrected count from the sheet. p_expected_available
-- is what the officer saw; if the app has moved on since (someone requested
-- the item), nothing changes, so a reservation is never overwritten.
-- A null count keeps the current value.
-- ---------------------------------------------------------------------------
create function public.sheet_set_stock(
  p_key text,
  p_category text,
  p_item text,
  p_available int,
  p_total int,
  p_expected_available int,
  p_officer text,
  p_reason text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item      public.inventory_items;
  v_officer   text := trim(coalesce(p_officer, ''));
  v_reason    text := trim(coalesce(p_reason, ''));
  v_available int;
  v_total     int;
begin
  if not exists (
    select 1 from public.export_keys k
    where k.key_hash = encode(sha256(convert_to(p_key, 'utf8')), 'hex') and k.can_write
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  if length(v_officer) not between 1 and 60 then raise exception 'Enter your name.'; end if;
  if length(v_reason) not between 1 and 200 then raise exception 'Enter a reason.'; end if;
  if p_available is null and p_total is null then raise exception 'Enter a new count.'; end if;

  select i.* into v_item
  from public.inventory_items i
  join public.inventory_categories c on c.id = i.category_id
  where c.name = p_category and i.name = p_item and i.is_active
  for update of i;
  if not found or v_item.stock_available is null then
    raise exception 'No item with a tracked count has that name.';
  end if;

  if v_item.stock_available is distinct from p_expected_available then
    raise exception 'Stock changed in the app since the last refresh. Check the new count and try again.';
  end if;

  v_available := coalesce(p_available, v_item.stock_available);
  v_total := coalesce(p_total, v_item.stock_total);
  if v_available < 0 or v_total < 0 then raise exception 'Counts must be 0 or more.'; end if;
  if v_available > v_total then raise exception 'Available cannot be more than the total.'; end if;

  perform set_config('app.stock_actor', v_officer || ' (sheet)', true);
  perform set_config('app.stock_reason', v_reason, true);

  update public.inventory_items
  set stock_available = v_available, stock_total = v_total, updated_at = now()
  where id = v_item.id;

  perform set_config('app.stock_actor', '', true);
  perform set_config('app.stock_reason', '', true);

  return jsonb_build_object('available', v_available, 'total', v_total);
end;
$$;

revoke execute on function public.sheet_set_stock(text, text, text, int, int, int, text, text) from public;
grant execute on function public.sheet_set_stock(text, text, text, int, int, int, text, text) to anon, authenticated;

create or replace function public.audit_export(p_key text)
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
        'reason', l.reason,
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
