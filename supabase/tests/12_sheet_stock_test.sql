-- Stock updates from the officers' sheet (docs/SHEETS_EXPORT_DESIGN.md): only a
-- key marked can_write may change counts, bad or outdated counts are refused,
-- and the log keeps the officer's name and reason.
begin;
create extension if not exists pgtap with schema extensions;

select plan(10);

insert into public.export_keys (key_hash, label, can_write) values
  (encode(sha256(convert_to('read-key', 'utf8')), 'hex'), 'read', false),
  (encode(sha256(convert_to('write-key', 'utf8')), 'hex'), 'write', true);

create temp table t as
  select c.name as category, i.name as item, i.stock_available as available, i.stock_total as total
  from public.inventory_items i join public.inventory_categories c on c.id = i.category_id
  where i.category_id = 'supplies-granting' and i.name = 'Ballpen';
grant all on t to anon;

create function pg_temp.apply(p_key text, p_available int, p_total int, p_expected int,
                              p_officer text default 'Ana', p_reason text default 'Restocked')
returns jsonb language sql as $$
  select public.sheet_set_stock(p_key, t.category, t.item, p_available, p_total, p_expected, p_officer, p_reason) from t;
$$;

set local role anon;
select throws_ok($$ select pg_temp.apply('read-key', 1, null, 30) $$, '42501', null, 'a read-only key cannot change stock');
select throws_ok($$ select pg_temp.apply('nope', 1, null, 30) $$, '42501', null, 'a wrong key cannot change stock');
select throws_ok($$ select pg_temp.apply('write-key', 99, 50, (select available from t)) $$,
  'P0001', 'Available cannot be more than the total.', 'available above total is refused');
select throws_ok($$ select pg_temp.apply('write-key', -1, null, (select available from t)) $$,
  'P0001', 'Counts must be 0 or more.', 'negative counts are refused');
select throws_ok($$ select pg_temp.apply('write-key', 1, null, (select available + 5 from t)) $$,
  'P0001', 'Stock changed in the app since the last refresh. Check the new count and try again.',
  'an outdated count is refused');
select throws_ok($$ select pg_temp.apply('write-key', 1, null, (select available from t), '  ') $$,
  'P0001', 'Enter your name.', 'the officer name is required');
select throws_ok($$ select pg_temp.apply('write-key', 1, null, (select available from t), 'Ana', '') $$,
  'P0001', 'Enter a reason.', 'the reason is required');
select lives_ok($$ select pg_temp.apply('write-key', 45, 60, (select available from t)) $$, 'a valid change is applied');
reset role;

select is(
  (select i.stock_available || '/' || i.stock_total from public.inventory_items i
   where i.category_id = 'supplies-granting' and i.name = 'Ballpen'),
  '45/60', 'both counts are saved'
);
select is(
  (select actor_name || ' / ' || reason from public.stock_log order by id desc limit 1),
  'Ana (sheet) / Restocked', 'the history keeps who and why'
);

select * from finish();
rollback;
