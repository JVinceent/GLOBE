-- B4 (part 1) — item requests: stock reserved on submit, the last-unit race,
-- validation, cancel / reject give stock back, given vs borrowed workflows,
-- returns give stock back, points, RLS, and the request lists' seed.
begin;
create extension if not exists pgtap with schema extensions;

select plan(34);

insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '21-01111@g.batstate-u.edu.ph', '{"full_name":"Ana"}'),
  ('b2222222-2222-2222-2222-222222222222', '21-02222@g.batstate-u.edu.ph', '{"full_name":"Ben"}'),
  ('c3333333-3333-3333-3333-333333333333', 'officer33@g.batstate-u.edu.ph', '{"full_name":"Officer"}');
update public.profiles set role = 'officer' where id = 'c3333333-3333-3333-3333-333333333333';

create temp table t (k text primary key, v jsonb);
grant all on t to authenticated, anon;

-- item(category, name) → its id, for readable tests.
create function pg_temp.item(p_category text, p_name text) returns uuid
language sql stable as $$
  select id from public.inventory_items where category_id = p_category and name = p_name;
$$;
create function pg_temp.stock(p_category text, p_name text) returns int
language sql stable as $$
  select stock_available from public.inventory_items where category_id = p_category and name = p_name;
$$;
create function pg_temp.lines(variadic p jsonb[]) returns jsonb
language sql immutable as $$ select jsonb_agg(x) from unnest(p) x $$;

-- --- seed: the request screens read the inventory ----------------------------
select is((select count(*)::int from public.inventory_items
           where category_id = 'supplies-granting' and request_icon is not null), 9, 'all 9 granting supplies are on the request list');
select is((select count(*)::int from public.inventory_items
           where category_id = 'borrowing' and request_icon is not null and is_loan), 7, 'all 7 borrowing items are loans on the request list');
select is((select count(*)::int from public.inventory_items
           where category_id = 'hygiene-granting' and request_icon is not null), 6, 'all 6 hygiene kits are on the request list');
select is((select count(*)::int from public.inventory_items
           where category_id = 'reviewer' and request_icon is not null), 6, 'Reviewer Hub request list has its 6 resources');

-- --- guests ------------------------------------------------------------------
set local role anon;
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1}]') $$, pg_temp.item('supplies-granting', 'Ballpen')),
  '42501', null, 'guests cannot request items'
);
reset role;

-- --- Ana requests supplies -----------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
insert into t values ('ana1', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('supplies-granting', 'Notebook'), 'qty', 2),
  jsonb_build_object('item_id', pg_temp.item('supplies-granting', 'Ballpen'), 'qty', 1))));
select is((select v->>'status' from t where k = 'ana1'), 'submitted', 'a new item request waits for the desk');
select matches((select v->>'ref_code' from t where k = 'ana1'), '^TXN-\d{4,}$', 'item requests get a TXN reference too');
select is(pg_temp.stock('supplies-granting', 'Notebook'), 10, 'submitting reserves the stock');
select is((select count(*)::int from public.request_items where request_id = (select (v->>'request_id')::uuid from t where k = 'ana1')),
          2, 'both lines are recorded');
select is((select kind::text || '/' || service_id || '/' || category_id from public.requests
           where id = (select (v->>'request_id')::uuid from t where k = 'ana1')),
          'supply_grant/schoolSupplies/supplies-granting', 'kind and service come from the category');

-- Validation
select throws_ok($$ select public.create_request('[]') $$, 'invalid_items', 'an empty cart is rejected');
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":11}]') $$, pg_temp.item('supplies-granting', 'Ballpen')),
  'invalid_items', 'more than 10 of one item is rejected');
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1},{"item_id":"%s","qty":1}]') $$,
         pg_temp.item('supplies-granting', 'Ballpen'), pg_temp.item('hygiene-granting', 'Soap')),
  'invalid_items', 'one request is one category');
select throws_ok($$ select public.create_request('[{"item_id":"nope","qty":1}]') $$, 'invalid_items', 'a bad id is rejected');
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1}]') $$, pg_temp.item('tutoring', 'Programming Fundamentals')),
  'not_requestable', 'tutoring slots are reserved, not requested');
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1}]') $$, pg_temp.item('reviewer', 'Programming Fundamentals Reviewer')),
  'not_requestable', '"Access" items stay a stub');

-- Untracked stock never runs out.
insert into t values ('ana-sheet', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('drrm', 'Emergency Contact Sheet'), 'qty', 1))));
select is(pg_temp.stock('drrm', 'Emergency Contact Sheet'), null, 'untracked stock stays untracked');

-- The last unit: Extra Bag has 1 left. Ana gets it, Ben doesn't.
insert into t values ('ana-bag', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('borrowing', 'Extra Bag'), 'qty', 1))));
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1}]') $$, pg_temp.item('borrowing', 'Extra Bag')),
  'out_of_stock', 'racing for the last unit: exactly one student gets it');
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1},{"item_id":"%s","qty":1}]') $$,
         pg_temp.item('borrowing', 'Stapler'), pg_temp.item('borrowing', 'Extra Bag')),
  'out_of_stock', 'one missing item fails the whole cart');
select is(pg_temp.stock('borrowing', 'Stapler'), 2, '…and reserves nothing');
select is((select action::text || ' ' || display_status_label from public.inventory_items_display
           where id = pg_temp.item('borrowing', 'Extra Bag')),
          'notifyMe OUT OF STOCK', 'Inventory switches to Notify Me at zero');
select is((select count(*)::int from public.request_items), 0, 'students cannot see each other''s request items');
select throws_ok(
  format($$ select public.cancel_request('%s') $$, (select (v->>'request_id') from t where k = 'ana1')),
  'request_not_found', 'students cannot cancel each other''s requests');

insert into t values ('ben-stapler', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('borrowing', 'Stapler'), 'qty', 1))));
insert into t values ('ben-wifi', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('wifi', 'Pocket WiFi Unit'), 'qty', 1))));
reset role;

-- --- Ana cancels: stock comes back -----------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select lives_ok(
  format($$ select public.cancel_request('%s') $$, (select (v->>'request_id') from t where k = 'ana1')),
  'a student can cancel a submitted item request');
select is(pg_temp.stock('supplies-granting', 'Notebook'), 12, 'cancelling gives the stock back');
insert into t values ('ana-glue', public.create_request(pg_temp.lines(
  jsonb_build_object('item_id', pg_temp.item('supplies-granting', 'Glue'), 'qty', 1))));
reset role;

-- --- The desk works them through -----------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);

-- Given items: submitted → ready → completed (picked up).
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana-glue'), 'ready');
select throws_ok(
  format($$ select public.advance_request('%s', 'in_progress') $$, (select v->>'request_id' from t where k = 'ana-glue')),
  'invalid_transition', 'given items don''t go on loan');
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana-glue'), 'completed');
select is(pg_temp.stock('supplies-granting', 'Glue'), 3, 'given items stay given');

-- Borrowed: submitted → ready → in_progress (on loan) → completed (returned).
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana-bag'), 'ready');
select throws_ok(
  format($$ select public.advance_request('%s', 'completed') $$, (select v->>'request_id' from t where k = 'ana-bag')),
  'invalid_transition', 'a loan can''t complete before it is picked up');
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana-bag'), 'in_progress');
select is(pg_temp.stock('borrowing', 'Extra Bag'), 0, 'on loan: still off the shelf');
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana-bag'), 'completed');
select is(pg_temp.stock('borrowing', 'Extra Bag'), 1, 'returning it puts it back');

-- Rejecting gives stock back.
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ben-stapler'), 'rejected');
select is(pg_temp.stock('borrowing', 'Stapler'), 2, 'rejecting gives the stock back');

-- WiFi has its own earn rule (+8), found by category.
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ben-wifi'), 'ready');
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ben-wifi'), 'in_progress');
select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ben-wifi'), 'completed');
select is((select sum(delta)::int from public.points_ledger where user_id = 'b2222222-2222-2222-2222-222222222222'),
          8, 'returning the Pocket WiFi earns the WiFi rule''s points');
select is((select count(*)::int from public.request_events
           where request_id = (select (v->>'request_id')::uuid from t where k = 'ben-wifi')),
          4, 'every step is in the audit trail');
reset role;

-- --- Anti-hoarding ---------------------------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select public.create_request(pg_temp.lines(jsonb_build_object('item_id', pg_temp.item('supplies-granting', 'Ballpen'), 'qty', 1)))
from generate_series(1, 5);
select throws_ok(
  format($$ select public.create_request('[{"item_id":"%s","qty":1}]') $$, pg_temp.item('supplies-granting', 'Pencil')),
  'too_many_open_requests', 'at most 5 open item requests per student');
reset role;

select * from finish();
rollback;
