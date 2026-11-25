-- B1 — profiles, sign-up trigger, RLS, set_user_role.
-- Run: npx supabase test db   (each file runs in a transaction, rolled back)

begin;
create extension if not exists pgtap with schema extensions;

select plan(21);

-- ---------------------------------------------------------------------------
-- Fixtures: users are created the way GoTrue does it — a row in auth.users —
-- so the real sign-up trigger runs.
-- ---------------------------------------------------------------------------
create temp table ids (name text primary key, id uuid);
grant select on ids to authenticated, anon;

insert into ids values
  ('maria',   '11111111-1111-1111-1111-111111111111'),
  ('juan',    '22222222-2222-2222-2222-222222222222'),
  ('google',  '33333333-3333-3333-3333-333333333333'),
  ('officer', '44444444-4444-4444-4444-444444444444'),
  ('admin',   '55555555-5555-5555-5555-555555555555');

-- SR Code sign-up path (metadata from supabase.auth.signUp data: {...})
insert into auth.users (id, email, raw_user_meta_data) values (
  (select id from ids where name = 'maria'),
  '21-00001@g.batstate-u.edu.ph',
  '{"full_name":"Maria Santos","sr_code":"21-00001","section":"CS-3101","program":"BS Computer Science"}'
);

-- ---------------------------------------------------------------------------
-- Sign-up trigger
-- ---------------------------------------------------------------------------
select is(
  (select sr_code from public.profiles where id = (select id from ids where name = 'maria')),
  '21-00001',
  'sign-up creates a profile with the SR Code from metadata'
);

select is(
  (select role::text from public.profiles where id = (select id from ids where name = 'maria')),
  'student',
  'new users are students by default'
);

select matches(
  (select referral_code from public.profiles where id = (select id from ids where name = 'maria')),
  '^[0-9A-F]{8}$',
  'new users get an 8-character referral code'
);

select throws_ok(
  $$ insert into auth.users (id, email, raw_user_meta_data)
     values (gen_random_uuid(), 'someone@gmail.com', '{"full_name":"Outsider"}') $$,
  'P0001',
  'email_domain_not_allowed',
  'sign-up with a non-school email domain is rejected'
);

select throws_ok(
  $$ insert into auth.users (id, email, raw_user_meta_data)
     values (gen_random_uuid(), 'other@g.batstate-u.edu.ph', '{"full_name":"Dup","sr_code":"21-00001"}') $$,
  '23505',
  null,
  'a second account cannot claim an SR Code already in use'
);

-- Referral by code (case-insensitive); unknown codes are ignored.
insert into auth.users (id, email, raw_user_meta_data)
select (select id from ids where name = 'juan'),
       '21-00002@g.batstate-u.edu.ph',
       jsonb_build_object('full_name', 'Juan Cruz', 'sr_code', '21-00002',
                          'referral_code', lower(p.referral_code))
from public.profiles p where p.id = (select id from ids where name = 'maria');

select is(
  (select referred_by from public.profiles where id = (select id from ids where name = 'juan')),
  (select id from ids where name = 'maria'),
  'a valid referral code links the new user to the referrer'
);

-- Google path: no sr_code in metadata, name from Google's "name".
insert into auth.users (id, email, raw_user_meta_data) values (
  (select id from ids where name = 'google'),
  '21-00003@g.batstate-u.edu.ph',
  '{"name":"Ana Reyes","referral_code":"NOPE1234"}'
);

select is(
  (select sr_code from public.profiles where id = (select id from ids where name = 'google')),
  '21-00003',
  'Google sign-up derives the SR Code from the email'
);

select is(
  (select full_name from public.profiles where id = (select id from ids where name = 'google')),
  'Ana Reyes',
  'Google sign-up takes the name from Google metadata'
);

select is(
  (select referred_by from public.profiles where id = (select id from ids where name = 'google')),
  null,
  'an unknown referral code is ignored, not an error'
);

-- Officer + admin (roles set directly as the DB owner, like a seed would).
insert into auth.users (id, email, raw_user_meta_data) values
  ((select id from ids where name = 'officer'), 'officer01@g.batstate-u.edu.ph', '{"full_name":"Officer One"}'),
  ((select id from ids where name = 'admin'),   'admin01@g.batstate-u.edu.ph',   '{"full_name":"Admin One"}');
update public.profiles set role = 'officer' where id = (select id from ids where name = 'officer');
update public.profiles set role = 'admin'   where id = (select id from ids where name = 'admin');

-- ---------------------------------------------------------------------------
-- RLS as a student (Maria)
-- ---------------------------------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from ids where name = 'maria'), 'role', 'authenticated')::text, true);

select is(
  (select count(*)::int from public.profiles),
  1,
  'a student sees only their own profile'
);

update public.profiles set full_name = 'Maria S. Santos' where id = (select id from ids where name = 'maria');
select is(
  (select full_name from public.profiles where id = (select id from ids where name = 'maria')),
  'Maria S. Santos',
  'a student can edit their own name'
);

select throws_ok(
  $$ update public.profiles set role = 'admin' where id = auth.uid() $$,
  '42501',
  null,
  'a student cannot change their own role'
);

select throws_ok(
  $$ update public.profiles set sr_code = '99-99999' where id = auth.uid() $$,
  '42501',
  null,
  'a student cannot change their SR Code directly'
);

update public.profiles set full_name = 'Hacked' where id = (select id from ids where name = 'juan');
reset role;
select is(
  (select full_name from public.profiles where id = (select id from ids where name = 'juan')),
  'Juan Cruz',
  'a student cannot edit another student''s profile'
);

set local role authenticated;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from ids where name = 'maria'), 'role', 'authenticated')::text, true);

select throws_ok(
  $$ select public.set_user_role((select id from ids where name = 'juan'), 'officer') $$,
  '42501',
  'forbidden',
  'a student cannot call set_user_role'
);

select throws_ok(
  $$ insert into public.profiles (id, full_name) values (gen_random_uuid(), 'Ghost') $$,
  '42501',
  null,
  'clients cannot insert profiles directly'
);

-- ---------------------------------------------------------------------------
-- Officer + admin
-- ---------------------------------------------------------------------------
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from ids where name = 'officer'), 'role', 'authenticated')::text, true);

select is(
  (select count(*)::int from public.profiles),
  5,
  'an officer sees every profile'
);

select set_config('request.jwt.claims',
  json_build_object('sub', (select id from ids where name = 'admin'), 'role', 'authenticated')::text, true);

select lives_ok(
  $$ select public.set_user_role((select id from ids where name = 'juan'), 'officer') $$,
  'an admin can promote a student to officer'
);

select throws_ok(
  $$ select public.set_user_role(auth.uid(), 'student') $$,
  'P0001',
  'cannot_demote_self',
  'an admin cannot demote themselves (avoids locking everyone out)'
);

reset role;
select is(
  (select role::text from public.profiles where id = (select id from ids where name = 'juan')),
  'officer',
  'set_user_role took effect'
);

-- ---------------------------------------------------------------------------
-- app_config is readable signed-out (update check runs before login)
-- ---------------------------------------------------------------------------
set local role anon;
select is(
  (select allowed_email_domain from public.app_config),
  'g.batstate-u.edu.ph',
  'anonymous users can read app_config'
);
reset role;

select * from finish();
rollback;
