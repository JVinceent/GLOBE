-- B1 — Auth & profiles (BACKEND.md §3.2, §3.4, §3.6)
--
-- Creates: user_role enum, app_config (single row), profiles (1:1 with
-- auth.users), role helpers, the sign-up trigger (domain lock + profile
-- creation), and RLS.
--
-- API evolution rule (BACKEND.md §3.5 / CLAUDE.md rule 8): once an app
-- version uses something here, change it additively only.

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------
create type public.user_role as enum ('student', 'officer', 'admin');

-- ---------------------------------------------------------------------------
-- app_config — one row. Read by everyone (signed out too): drives the
-- in-app update check (§7.4) and the sign-up domain lock (§3.6).
-- ---------------------------------------------------------------------------
create table public.app_config (
  id                    boolean primary key default true check (id),
  latest_version        text not null default '1.0.0',
  min_supported_version text not null default '1.0.0',
  download_url          text,
  maintenance_message   text,
  -- Sign-ups must use this email domain. Officers use it too.
  allowed_email_domain  text not null default 'g.batstate-u.edu.ph',
  updated_at            timestamptz not null default now()
);

comment on table public.app_config is
  'Single-row app settings: version gate (update prompt) and sign-up email domain.';

insert into public.app_config default values;

-- ---------------------------------------------------------------------------
-- profiles — public face of auth.users. Created by trigger on sign-up.
-- ---------------------------------------------------------------------------
create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  -- Null only for Google sign-ins whose email isn't an SR Code; they confirm
  -- it in the first-sign-in completion step (B1, Google part).
  sr_code       text unique check (sr_code ~ '^[A-Za-z0-9-]{3,32}$'),
  full_name     text not null check (length(trim(full_name)) between 1 and 120),
  section       text check (section is null or length(section) <= 40),
  program       text check (program is null or length(program) <= 80),
  role          public.user_role not null default 'student',
  referral_code text not null unique
                  default upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)),
  referred_by   uuid references public.profiles (id) on delete set null
                  check (referred_by is distinct from id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on column public.profiles.sr_code is
  'BatStateU SR Code. Login fallback maps it to <sr_code>@<allowed_email_domain>.';

create index profiles_referred_by_idx on public.profiles (referred_by);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- updated_at maintenance (shared by later tables too).
create function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function public.touch_updated_at();

create trigger app_config_touch_updated_at
  before update on public.app_config
  for each row execute function public.touch_updated_at();

-- Role checks for RLS. SECURITY DEFINER so policies on profiles can call
-- them without recursing into profiles' own RLS.
create function public.current_role_is(wanted public.user_role[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = any (wanted)
  );
$$;

create function public.is_officer()
returns boolean
language sql
stable
set search_path = ''
as $$ select public.current_role_is(array['officer', 'admin']::public.user_role[]); $$;

create function public.is_admin()
returns boolean
language sql
stable
set search_path = ''
as $$ select public.current_role_is(array['admin']::public.user_role[]); $$;

-- ---------------------------------------------------------------------------
-- Sign-up trigger: enforce the email domain, then create the profile.
--
-- Metadata comes from supabase.auth.signUp(data: {...}) for the SR Code
-- path, or from Google (full_name / name) for the Google path.
-- Raising here aborts the auth.users insert, so the sign-up fails.
-- ---------------------------------------------------------------------------
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta        jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  domain      text;
  local_part  text;
  v_sr_code   text;
  v_name      text;
  v_referrer  uuid;
begin
  select allowed_email_domain into domain from public.app_config;

  if new.email is null or lower(split_part(new.email, '@', 2)) <> lower(domain) then
    raise exception 'email_domain_not_allowed'
      using hint = format('Sign up with your @%s account.', domain);
  end if;

  local_part := split_part(new.email, '@', 1);

  -- SR Code: explicit (SR Code sign-up) or derived from the email (Google).
  v_sr_code := nullif(trim(meta ->> 'sr_code'), '');
  if v_sr_code is null and local_part ~ '^[A-Za-z0-9-]{3,32}$' then
    v_sr_code := local_part;
  end if;

  v_name := coalesce(
    nullif(trim(meta ->> 'full_name'), ''),
    nullif(trim(meta ->> 'name'), ''),
    local_part
  );

  -- Referral: ignore unknown codes rather than failing the sign-up.
  if nullif(trim(meta ->> 'referral_code'), '') is not null then
    select p.id into v_referrer
    from public.profiles p
    where p.referral_code = upper(trim(meta ->> 'referral_code'));
  end if;

  insert into public.profiles (id, sr_code, full_name, section, program, referred_by)
  values (
    new.id,
    v_sr_code,
    v_name,
    nullif(trim(meta ->> 'section'), ''),
    nullif(trim(meta ->> 'program'), ''),
    v_referrer
  );

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Admin RPC: change a user's role (the only way `role` changes).
-- ---------------------------------------------------------------------------
create function public.set_user_role(target uuid, new_role public.user_role)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if target = (select auth.uid()) and new_role <> 'admin' then
    raise exception 'cannot_demote_self';
  end if;
  update public.profiles set role = new_role where id = target;
end;
$$;

-- ---------------------------------------------------------------------------
-- Privileges + RLS
-- ---------------------------------------------------------------------------
alter table public.app_config enable row level security;
alter table public.profiles enable row level security;

-- app_config: anyone reads; admins update.
create policy "app_config: anyone can read"
  on public.app_config for select
  to anon, authenticated
  using (true);

create policy "app_config: admins can update"
  on public.app_config for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- profiles: own row, or every row for officers/admins.
create policy "profiles: read own, officers read all"
  on public.profiles for select
  to authenticated
  using (id = (select auth.uid()) or public.is_officer());

create policy "profiles: update own"
  on public.profiles for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Column-level: students may edit only these. role / sr_code / referral
-- fields change through SECURITY DEFINER functions only.
revoke update on public.profiles from authenticated;
grant update (full_name, section, program) on public.profiles to authenticated;

-- No direct inserts/deletes from clients (the trigger inserts; deleting the
-- auth user cascades).
revoke insert, delete on public.profiles from anon, authenticated;
revoke all on public.profiles from anon;
revoke insert, delete, update on public.app_config from anon;

-- Functions: lock down, then grant what clients call.
revoke execute on function public.set_user_role(uuid, public.user_role) from public, anon;
grant execute on function public.set_user_role(uuid, public.user_role) to authenticated;
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.current_role_is(public.user_role[]) from public, anon;
