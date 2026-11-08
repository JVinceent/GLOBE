-- B2 — catalog: seed content, derived stock status, read/write rules.
begin;
create extension if not exists pgtap with schema extensions;

select plan(14);

-- Seed matches the app's fixtures.
select is((select count(*)::int from public.services), 7, 'seed: 7 services');
select is((select count(*)::int from public.inventory_categories), 14, 'seed: 14 inventory categories');
select is((select count(*)::int from public.print_options where kind = 'paper'), 4, 'seed: 4 paper types');
select ok((select count(*) from public.events) > 0 and (select count(*) from public.faqs) > 0, 'seed: events and FAQs');

-- Derived display status from stock.
select is(
  (select display_status_label || '|' || display_status_type || '|' || display_sub
   from public.inventory_items_display where category_id = 'wifi' and name = 'Pocket WiFi Unit'),
  '2 LEFT|attention|Available: 2 of 4',
  'low stock (≤3) shows N LEFT as attention, with an Available: X of Y subtitle'
);
select is(
  (select display_status_label || '|' || display_status_type
   from public.inventory_items_display where category_id = 'supplies-granting' and name = 'Folder'),
  'OUT OF STOCK|unavailable',
  'zero stock shows OUT OF STOCK'
);
select is(
  (select display_status_label from public.inventory_items_display where category_id = 'tutoring' and name = 'Database Systems'),
  'FULL',
  'rows without stock tracking keep their explicit label'
);

-- Fixtures: a student and an officer.
insert into auth.users (id, email, raw_user_meta_data) values
  ('77777777-7777-7777-7777-777777777777', '21-07777@g.batstate-u.edu.ph', '{"full_name":"Student"}'),
  ('88888888-8888-8888-8888-888888888888', 'officer88@g.batstate-u.edu.ph', '{"full_name":"Officer"}');
update public.profiles set role = 'officer' where id = '88888888-8888-8888-8888-888888888888';

-- Guests (signed out) can read the catalog but not write it.
set local role anon;
select ok((select count(*) from public.inventory_items_display) > 0, 'guests can read inventory');
select throws_ok(
  $$ update public.inventory_items set stock_available = 99 where name = 'Soap' $$,
  '42501', null, 'guests cannot change stock'
);
reset role;

-- Students can read but their writes change nothing (RLS filters them out).
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"77777777-7777-7777-7777-777777777777","role":"authenticated"}', true);
update public.inventory_items set stock_available = 99 where category_id = 'hygiene' and name = 'Soap';
reset role;
select is(
  (select stock_available from public.inventory_items where category_id = 'hygiene' and name = 'Soap'),
  6,
  'a student cannot change stock'
);

-- Officers update stock; the derived label follows.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"88888888-8888-8888-8888-888888888888","role":"authenticated"}', true);
update public.inventory_items set stock_available = 0 where category_id = 'hygiene' and name = 'Soap';
select is(
  (select display_status_label from public.inventory_items_display where category_id = 'hygiene' and name = 'Soap'),
  'OUT OF STOCK',
  'an officer sets stock to 0 and the item shows OUT OF STOCK'
);
update public.inventory_items set is_active = false where category_id = 'hygiene' and name = 'Face Masks';
reset role;

set local role anon;
select is(
  (select count(*)::int from public.inventory_items_display where category_id = 'hygiene' and name = 'Face Masks'),
  0,
  'hidden (inactive) items disappear for students and guests'
);
reset role;

select throws_ok(
  $$ update public.inventory_items set stock_available = 50 where category_id = 'wifi' and name = 'Pocket WiFi Unit' $$,
  '23514', null, 'stock available can never exceed stock total'
);

select ok(
  exists (select 1 from pg_publication_tables
          where pubname = 'supabase_realtime' and tablename = 'inventory_items'),
  'inventory_items is published for realtime'
);

select * from finish();
rollback;
