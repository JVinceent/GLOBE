-- B4 (part 2) — slot reservations (earliest open, no overbooking, one per
-- student, cancel frees, desk completes + points) and watches.
begin;
create extension if not exists pgtap with schema extensions;

select plan(16);

insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '21-01111@g.batstate-u.edu.ph', '{"full_name":"Ana"}'),
  ('b2222222-2222-2222-2222-222222222222', '21-02222@g.batstate-u.edu.ph', '{"full_name":"Ben"}'),
  ('c3333333-3333-3333-3333-333333333333', 'officer33@g.batstate-u.edu.ph', '{"full_name":"Officer"}');
update public.profiles set role = 'officer' where id = 'c3333333-3333-3333-3333-333333333333';

-- Binding: a 1-place slot tomorrow and a 2-place slot the day after; a past one.
insert into public.slots (id, category_id, starts_at, ends_at, capacity) values
  ('51000000-0000-0000-0000-000000000001', 'binding', now() + interval '1 day', now() + interval '1 day 1 hour', 1),
  ('51000000-0000-0000-0000-000000000002', 'binding', now() + interval '2 days', now() + interval '2 days 1 hour', 2),
  ('51000000-0000-0000-0000-000000000000', 'binding', now() - interval '1 day', now() - interval '23 hours', 5);

create temp table t (k text primary key, v jsonb);
grant all on t to authenticated;

set local role anon;
select throws_ok($$ select public.reserve_slot('binding') $$, '42501', null, 'guests cannot reserve');
select is((select open_places from public.slot_availability where category_id = 'binding'), 3,
          'anyone can see open places (future slots only)');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
insert into t values ('ana', public.reserve_slot('binding'));
select is((select (v->>'starts_at')::timestamptz from t where k = 'ana'),
          (select starts_at from public.slots where id = '51000000-0000-0000-0000-000000000001'),
          'the earliest open slot is booked');
select throws_ok($$ select public.reserve_slot('binding') $$, 'already_reserved', 'one open reservation per service');
select throws_ok($$ select public.reserve_slot('tutoring') $$, 'not_reservable', 'tutoring needs a subject');
select lives_ok(
  format($$ select public.watch_item('%s') $$,
         (select id from public.inventory_items where category_id = 'wifi' and name = 'Globe 5G Connectivity Voucher')),
  'Notify Me records a watch');
select lives_ok(
  format($$ select public.watch_item('%s') $$,
         (select id from public.inventory_items where category_id = 'wifi' and name = 'Globe 5G Connectivity Voucher')),
  'watching twice is fine');
reset role;

-- Ben gets the next slot; the full one is skipped, never overbooked.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
insert into t values ('ben', public.reserve_slot('binding'));
select is((select (v->>'starts_at')::timestamptz from t where k = 'ben'),
          (select starts_at from public.slots where id = '51000000-0000-0000-0000-000000000002'),
          'a full slot is skipped for the next one');
select is((select count(*)::int from public.stock_watches), 0, 'students cannot see each other''s watches');
select throws_ok(
  $$ insert into public.slots (category_id, starts_at, ends_at, capacity) values ('printing', now() + interval '1 day', now() + interval '1 day 1 hour', 9) $$,
  '42501', null, 'students cannot add slots (B5 console is officer-only)');
select lives_ok(format($$ select public.cancel_request('%s') $$, (select v->>'request_id' from t where k = 'ben')),
                'a student can cancel a reservation');
reset role;
select is((select booked from public.slots where id = '51000000-0000-0000-0000-000000000002'), 0,
          'cancelling frees the place');

-- The desk: Ana came → completed, +15 binding points; no other steps allowed.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select throws_ok(format($$ select public.advance_request('%s', 'queued') $$, (select v->>'request_id' from t where k = 'ana')),
                 'invalid_transition', 'a reservation only goes to completed');
select lives_ok(
  $$ insert into public.slots (category_id, starts_at, ends_at, capacity) values ('printing', now() + interval '1 day', now() + interval '1 day 1 hour', 4) $$,
  'officers add slots from the console');
select lives_ok(format($$ select public.advance_request('%s', 'completed') $$, (select v->>'request_id' from t where k = 'ana')),
                'the desk marks the student as attended');
select is((select sum(delta)::int from public.points_ledger where user_id = 'a1111111-1111-1111-1111-111111111111'),
          15, 'binding earns its rule''s points');
reset role;

select * from finish();
rollback;
