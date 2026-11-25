-- Google first sign-in: no consent needed to create the account (provider is
-- google), then complete_profile records section, program and consent.
begin;
create extension if not exists pgtap with schema extensions;

select plan(5);

insert into auth.users (id, email, raw_user_meta_data, raw_app_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '24-01111@g.batstate-u.edu.ph',
   '{"name":"Gina Google"}', '{"provider":"google"}');

select is((select sr_code from public.profiles where id = 'a1111111-1111-1111-1111-111111111111'), '24-01111',
          'a Google sign-up gets its SR Code from the school email');
select is((select privacy_consent_version from public.profiles where id = 'a1111111-1111-1111-1111-111111111111'), null,
          'and has not consented yet');

set local role anon;
select throws_ok($$ select public.complete_profile('BSCS 3A', 'BSCS', 'v1') $$, '42501', null,
                 'guests cannot call it');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a1111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok($$ select public.complete_profile(' ', 'BSCS', 'v1') $$, 'invalid_profile', 'blank section is refused');
select public.complete_profile('BSCS 3A', 'BSCS', '2026-11-09');
reset role;

select ok((select section = 'BSCS 3A' and program = 'BSCS' and privacy_consent_version = '2026-11-09'
                  and privacy_consented_at is not null
           from public.profiles where id = 'a1111111-1111-1111-1111-111111111111'),
          'section, program and consent are recorded together');

select * from finish();
rollback;
