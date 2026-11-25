-- Every new request carries app_config.pickup_location (tutoring keeps its
-- own place), and changing the config changes it for the next request.
begin;
create extension if not exists pgtap with schema extensions;

select plan(3);

insert into auth.users (id, email, raw_user_meta_data) values
  ('a1111111-1111-1111-1111-111111111111', '21-01111@g.batstate-u.edu.ph', '{"full_name":"Ana"}');

insert into public.requests (id, user_id, service_id, kind, status, pickup_location) values
  ('e1000000-0000-0000-0000-000000000001', 'a1111111-1111-1111-1111-111111111111', 'printing', 'printing', 'queued', 'old text');
select is((select pickup_location from public.requests where id = 'e1000000-0000-0000-0000-000000000001'),
          'CICSSC Office, Ground Floor, Left Wing', 'a new request gets the configured pickup place');

insert into public.requests (id, user_id, category_id, kind, status, pickup_location) values
  ('e1000000-0000-0000-0000-000000000002', 'a1111111-1111-1111-1111-111111111111', 'tutoring', 'tutoring', 'approved', 'CICS Tutoring Area');
select is((select pickup_location from public.requests where id = 'e1000000-0000-0000-0000-000000000002'),
          'CICS Tutoring Area', 'tutoring keeps its own meeting place');

update public.app_config set pickup_location = 'Room 101';
insert into public.requests (id, user_id, service_id, kind, status) values
  ('e1000000-0000-0000-0000-000000000003', 'a1111111-1111-1111-1111-111111111111', 'printing', 'printing', 'queued');
select is((select pickup_location from public.requests where id = 'e1000000-0000-0000-0000-000000000003'),
          'Room 101', 'changing app_config changes the next request');

select * from finish();
rollback;
