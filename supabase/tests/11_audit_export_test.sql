-- Officer records export (docs/SHEETS_EXPORT_DESIGN.md): stock changes are
-- logged, the report needs the sheet's key, and app users can't read the
-- new tables.
begin;
create extension if not exists pgtap with schema extensions;

select plan(11);

insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '21-01111@g.batstate-u.edu.ph', '{"full_name":"Ana"}'),
  ('c3333333-3333-3333-3333-333333333333', 'officer33@g.batstate-u.edu.ph', '{"full_name":"Officer"}');
update public.profiles set role = 'officer' where id = 'c3333333-3333-3333-3333-333333333333';

insert into public.export_keys (key_hash, label)
values (encode(sha256(convert_to('test-key', 'utf8')), 'hex'), 'test');

create temp table t (k text primary key, v jsonb);
grant all on t to authenticated, anon;

create function pg_temp.item(p_name text) returns uuid language sql stable as $$
  select id from public.inventory_items where category_id = 'supplies-granting' and name = p_name;
$$;

-- --- app users can't touch the new tables ------------------------------------
set local role anon;
select throws_ok('select * from public.stock_log', '42501', null, 'guests cannot read the stock log');
select throws_ok('select * from public.export_keys', '42501', null, 'guests cannot read export keys');
select throws_ok($$ select public.audit_export('wrong') $$, '42501', null, 'a wrong key gets nothing');
select throws_ok('select public.audit_export(null)', '42501', null, 'a missing key gets nothing');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok('select * from public.stock_log', '42501', null, 'students cannot read the stock log');

-- --- Ana requests a notebook -------------------------------------------------
insert into t values ('ana', public.create_request(
  jsonb_build_array(jsonb_build_object('item_id', pg_temp.item('Notebook'), 'qty', 2))));
reset role;

-- The whole test is one transaction, so now() never moves. Push the request an
-- hour back to keep it apart from the manual edit below.
update public.requests set created_at = created_at - interval '1 hour';
update public.request_events set at = at - interval '1 hour';
update public.stock_log set at = at - interval '1 hour';

select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
update public.inventory_items set stock_available = stock_available - 1 where id = pg_temp.item('Ballpen');
update public.inventory_items set info = info where id = pg_temp.item('Ballpen');

set local role anon;
insert into t values ('report', public.audit_export('test-key'));
reset role;

select is(
  (select jsonb_array_length(v->'stock_history') from t where k = 'report'),
  2, 'only real stock changes are logged'
);
select is(
  (select v->'stock_history'->0->>'item' || ' / ' || (v->'stock_history'->0->>'change') || ' / ' || (v->'stock_history'->0->>'by')
   from t where k = 'report'),
  'Ballpen / -1 / Officer', 'a manual edit records who made it, newest first'
);
select is(
  (select v->'stock_history'->0->>'ref' from t where k = 'report'),
  null, 'a manual edit has no reference number'
);
select is(
  (select v->'stock_history'->1->>'ref' from t where k = 'report'),
  (select v->>'ref_code' from t where k = 'ana'), 'a request-driven change shows its reference'
);
select is(
  (select v->'transactions'->0->>'email' from t where k = 'report'),
  '21-01111@g.batstate-u.edu.ph', 'transactions carry the student email'
);
select is(
  (select v->'transactions'->0->>'items' from t where k = 'report'),
  '2 × Notebook', 'transactions list items and quantities'
);

select * from finish();
rollback;
