begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, raw_user_meta_data)
values
  ('f1000000-0000-0000-0000-000000000001', '31-00001@g.batstate-u.edu.ph', '{"full_name":"Referrer"}'),
  ('f1000000-0000-0000-0000-000000000004', '34-00004@g.batstate-u.edu.ph', '{"full_name":"Unrelated account"}');

insert into auth.users (id, email, email_confirmed_at, raw_user_meta_data)
select 'f1000000-0000-0000-0000-000000000002'::uuid, '32-00002@g.batstate-u.edu.ph', now(),
       jsonb_build_object('referral_code', referral_code)
from public.profiles where id = 'f1000000-0000-0000-0000-000000000001'
union all
select 'f1000000-0000-0000-0000-000000000003', '33-00003@g.batstate-u.edu.ph', null,
       jsonb_build_object('referral_code', referral_code)
from public.profiles where id = 'f1000000-0000-0000-0000-000000000001';

insert into public.requests (id, user_id, service_id, kind, status)
values ('f2000000-0000-0000-0000-000000000001', 'f1000000-0000-0000-0000-000000000002', 'printing', 'printing', 'completed');

insert into public.points_ledger (user_id, delta, reason, request_id)
values ('f1000000-0000-0000-0000-000000000001', 50, 'referral', 'f2000000-0000-0000-0000-000000000001'),
       ('f1000000-0000-0000-0000-000000000001', 10, 'signup', null);

select ok(not has_function_privilege('anon', 'public.my_referral_overview()', 'EXECUTE'), 'anon cannot read referrals');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"f1000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
select is(public.my_referral_overview() ->> 'joined', '1', 'only confirmed invitees count as joined');
select is(public.my_referral_overview() ->> 'points_earned', '50', 'referral points exclude sign-up bonuses');
select is(jsonb_array_length(public.my_referral_overview() -> 'recent'), 2, 'only own invitees are returned');
select ok(
  public.my_referral_overview() -> 'recent' @> '[{"masked_email":"3*****@g.batstate-u.edu.ph","completed":true}]'::jsonb,
  'awarded referral is completed and email is masked'
);
select ok(
  public.my_referral_overview() -> 'recent' @> '[{"completed":false}]'::jsonb,
  'referral without an award stays pending'
);

select set_config('request.jwt.claims', '{"sub":"f1000000-0000-0000-0000-000000000004","role":"authenticated"}', true);
select is(jsonb_array_length(public.my_referral_overview() -> 'recent'), 0, 'another caller cannot read the inviter’s referrals');

select * from finish();
rollback;
