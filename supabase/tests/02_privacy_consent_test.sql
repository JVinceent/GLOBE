-- B1 — privacy consent is required for SR Code (email) sign-ups and recorded.
begin;
create extension if not exists pgtap with schema extensions;

select plan(4);

select throws_ok(
  $$ insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data)
     values (gen_random_uuid(), '21-00100@g.batstate-u.edu.ph',
             '{"provider":"email"}', '{"full_name":"No Consent","sr_code":"21-00100"}') $$,
  'P0001',
  'privacy_consent_required',
  'an SR Code sign-up without consent is rejected'
);

insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data)
values ('66666666-6666-6666-6666-666666666666', '21-00101@g.batstate-u.edu.ph',
        '{"provider":"email"}',
        '{"full_name":"With Consent","sr_code":"21-00101","privacy_consent_version":"2026-11-08"}');

select is(
  (select privacy_consent_version from public.profiles where id = '66666666-6666-6666-6666-666666666666'),
  '2026-11-08',
  'the agreed Privacy Notice version is recorded'
);

select isnt(
  (select privacy_consented_at from public.profiles where id = '66666666-6666-6666-6666-666666666666'),
  null,
  'the consent time is recorded'
);

-- Google sign-ups consent later, in the completion step.
select lives_ok(
  $$ insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data)
     values (gen_random_uuid(), '21-00102@g.batstate-u.edu.ph',
             '{"provider":"google"}', '{"name":"Google User"}') $$,
  'a Google sign-up is not blocked at creation (consents in the completion step)'
);

select * from finish();
rollback;
