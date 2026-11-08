-- B3 — printing: submit (server price, queue number, ref code), queue
-- position, cancel rules, officer workflow, points on completion, RLS.
begin;
create extension if not exists pgtap with schema extensions;

select plan(30);

-- Fixtures: two students and an officer, plus their uploaded files.
insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '21-01111@g.batstate-u.edu.ph', '{"full_name":"Ana"}'),
  ('b2222222-2222-2222-2222-222222222222', '21-02222@g.batstate-u.edu.ph', '{"full_name":"Ben"}'),
  ('c3333333-3333-3333-3333-333333333333', 'officer33@g.batstate-u.edu.ph', '{"full_name":"Officer"}');
update public.profiles set role = 'officer' where id = 'c3333333-3333-3333-3333-333333333333';

insert into storage.objects (bucket_id, name) values
  ('print-files', 'a1111111-1111-1111-1111-111111111111/x1/thesis.pdf'),
  ('print-files', 'a1111111-1111-1111-1111-111111111111/x2/notes.pdf'),
  ('print-files', 'b2222222-2222-2222-2222-222222222222/y1/report.pdf');

create temp table t (k text primary key, v jsonb);
grant all on t to authenticated, anon;

-- Guests can't submit at all.
set local role anon;
select throws_ok(
  $$ select public.submit_print_request('x/y.pdf', 'y.pdf', 'Legal', 'Color', 'High Quality', 'Grouped', null, 1) $$,
  '42501', null, 'guests cannot submit print requests'
);
reset role;

-- Ana submits: Legal ₱2.50 + High Quality ₱0.50 + Color ₱0 = ₱3.00 × 2 copies.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
insert into t values ('ana1', public.submit_print_request(
  'a1111111-1111-1111-1111-111111111111/x1/thesis.pdf', 'thesis.pdf',
  'Legal', 'Color', 'High Quality', 'Grouped', null, 2));
select is((select (v->>'total')::numeric from t where k = 'ana1'), 6.00, 'the server computes the price');
select is((select (v->>'queue_number')::int from t where k = 'ana1'), 1, 'first request of the day is queue #1');
select matches((select v->>'ref_code' from t where k = 'ana1'), '^TXN-\d{4,}$', 'reference code looks like TXN-0001');

select throws_ok(
  $$ select public.submit_print_request('b2222222-2222-2222-2222-222222222222/y1/report.pdf', 'report.pdf',
       'Legal', 'Color', 'Standard', 'Grouped', null, 1) $$,
  'invalid_file_path', 'cannot submit a file from someone else''s folder'
);
select throws_ok(
  $$ select public.submit_print_request('a1111111-1111-1111-1111-111111111111/nope/missing.pdf', 'missing.pdf',
       'Legal', 'Color', 'Standard', 'Grouped', null, 1) $$,
  'file_not_uploaded', 'the file must be uploaded first'
);
select throws_ok(
  $$ select public.submit_print_request('a1111111-1111-1111-1111-111111111111/x2/notes.pdf', 'notes.pdf',
       'Gold Leaf', 'Color', 'Standard', 'Grouped', null, 1) $$,
  'invalid_print_option', 'unknown paper is rejected'
);
select throws_ok(
  $$ select public.submit_print_request('a1111111-1111-1111-1111-111111111111/x2/notes.pdf', 'notes.pdf',
       'Legal', 'Color', 'Standard', 'Grouped', null, 51) $$,
  'invalid_copies', 'more than 50 copies is rejected'
);
select throws_ok(
  $$ select public.submit_print_request('a1111111-1111-1111-1111-111111111111/x2/notes.pdf', 'notes.pdf',
       'Legal', 'Color', 'Standard', 'Grouped', 'page five', 1) $$,
  'invalid_page_range', 'a nonsense page range is rejected'
);

select throws_ok(
  $$ insert into public.requests (user_id, service_id, kind, status)
     values ('a1111111-1111-1111-1111-111111111111', 'printing', 'printing', 'completed') $$,
  '42501', null, 'students cannot write requests directly'
);
reset role;

-- Ben submits next, with a custom range: Short ₱1.50 − Draft ₱0.50 − B&W ₱0.25.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
insert into t values ('ben1', public.submit_print_request(
  'b2222222-2222-2222-2222-222222222222/y1/report.pdf', 'report.pdf',
  'Short Bond Paper', 'Black & White', 'Draft', 'Collated', '1-3, 5', 1));
select is((select (v->>'total')::numeric from t where k = 'ben1'), 0.75, 'modifiers can lower the price');
select is((select (v->>'queue_number')::int from t where k = 'ben1'), 2, 'the next request gets queue #2');

select is(
  (select public.queue_ahead(r) from public.requests r where r.id = (select (v->>'request_id')::uuid from t where k = 'ben1')),
  1, 'Ben sees one person ahead'
);
select is((select count(*)::int from public.requests), 1, 'students only see their own requests');
select is((select count(*)::int from public.print_jobs), 1, 'students only see their own print jobs');
reset role;

-- Unit price never drops below ₱0.50.
update public.print_options set rate = 0.5 where kind = 'paper' and name = 'Short Bond Paper';
insert into storage.objects (bucket_id, name) values ('print-files', 'b2222222-2222-2222-2222-222222222222/y2/cheap.pdf');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b2222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
insert into t values ('ben2', public.submit_print_request(
  'b2222222-2222-2222-2222-222222222222/y2/cheap.pdf', 'cheap.pdf',
  'Short Bond Paper', 'Black & White', 'Draft', 'Grouped', null, 3));
select is((select (v->>'total')::numeric from t where k = 'ben2'), 1.50, 'unit price floors at ₱0.50');

-- Ben cancels his second job while it is still queued.
select lives_ok(
  $$ select public.cancel_request((select (v->>'request_id')::uuid from t where k = 'ben2')) $$,
  'a student can cancel a queued request'
);
select throws_ok(
  $$ select public.cancel_request((select (v->>'request_id')::uuid from t where k = 'ana1')) $$,
  'request_not_found', 'a student cannot cancel someone else''s request'
);
select throws_ok(
  $$ select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ben1'), 'in_progress') $$,
  'not_officer', 'students cannot advance requests'
);
reset role;

-- The officer works Ana's job through to completion.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c3333333-3333-3333-3333-333333333333","role":"authenticated"}', true);
select is((select count(*)::int from public.requests), 3, 'officers see every request');
select throws_ok(
  $$ select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana1'), 'completed') $$,
  'invalid_transition', 'steps cannot be skipped'
);
select lives_ok($$ select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana1'), 'in_progress') $$, 'officer moves the job to in_progress');
select is((select now_serving from public.queue_counters where service_id = 'printing'), 1,
  'starting a job updates Now Serving');
select is(
  (select public.queue_ahead(r) from public.requests r where r.id = (select (v->>'request_id')::uuid from t where k = 'ben1')),
  0, 'Ben moves up once Ana''s job starts'
);
select lives_ok($$ select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana1'), 'ready') $$, 'officer moves the job to ready');
select lives_ok($$ select public.advance_request((select (v->>'request_id')::uuid from t where k = 'ana1'), 'completed') $$, 'officer moves the job to completed');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok(
  $$ select public.cancel_request((select (v->>'request_id')::uuid from t where k = 'ana1')) $$,
  'not_cancellable', 'a completed request cannot be cancelled'
);
select is((select (public.my_points_summary()->>'balance')::int), 5, 'completing a print job earns the flat +5 (D8)');
select is((select (public.my_points_summary()->>'completed_requests')::int), 1, 'the summary counts completed requests');
select is(
  (select array_agg(to_status::text order by at, id) from public.request_events
   where request_id = (select (v->>'request_id')::uuid from t where k = 'ana1')),
  array['queued', 'in_progress', 'ready', 'completed'],
  'every step is recorded in the audit trail'
);
reset role;

select * from finish();
rollback;
