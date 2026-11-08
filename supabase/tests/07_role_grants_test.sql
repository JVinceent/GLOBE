-- Pre-approved roles: a listed email signs up with its role, everyone else
-- is a student, an existing account is promoted when listed, and clients
-- can't see or edit the list.
begin;
create extension if not exists pgtap with schema extensions;

select plan(5);

insert into public.role_grants (email, role) values ('99-00001@g.batstate-u.edu.ph', 'admin');

insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '99-00001@G.batstate-u.edu.ph', '{"full_name":"Council Admin"}'),
  ('b2222222-2222-2222-2222-222222222222', '99-00002@g.batstate-u.edu.ph', '{"full_name":"Plain Student"}');

select is((select role::text from public.profiles where id = 'a1111111-1111-1111-1111-111111111111'), 'admin',
          'a listed email signs up as admin (case-insensitive)');
select is((select role::text from public.profiles where id = 'b2222222-2222-2222-2222-222222222222'), 'student',
          'everyone else signs up as a student');

insert into public.role_grants (email, role) values ('99-00002@g.batstate-u.edu.ph', 'officer');
select is((select role::text from public.profiles where id = 'b2222222-2222-2222-2222-222222222222'), 'officer',
          'listing an existing account applies the role now');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select * from public.role_grants $$, '42501', null, 'even admins cannot read the list from the app');
select throws_ok($$ insert into public.role_grants values ('x@g.batstate-u.edu.ph', 'admin') $$, '42501', null,
                 'nobody can add themselves from the app');
reset role;

select * from finish();
rollback;
