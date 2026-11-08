-- Pre-approved roles (BACKEND.md §11 Q4): an email listed here gets its role
-- the moment the account is created (SR Code sign-up or Google), so the first
-- admin needs no hand edit in Studio, and the council's emails can be lined
-- up before they sign in. Listing an email that already has an account
-- applies the role right away.
--
-- Server-only: no client can read or write this table — rows are added from
-- the Studio SQL editor by the project owner. Emails are NOT seeded here so
-- personal addresses stay out of git. Additive change only (CLAUDE.md rule 8).

create table public.role_grants (
  email      text primary key check (email = lower(trim(email)) and email like '%@%'),
  role       public.user_role not null,
  note       text,
  created_at timestamptz not null default now()
);

comment on table public.role_grants is
  'Emails that get a role on sign-up (e.g. council admins). Owner-managed in Studio; no client access.';

alter table public.role_grants enable row level security;
revoke all on public.role_grants from anon, authenticated;

-- Same as 20261108000002 plus the role lookup.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta        jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  provider    text := new.raw_app_meta_data ->> 'provider';
  domain      text;
  local_part  text;
  v_sr_code   text;
  v_name      text;
  v_referrer  uuid;
  v_consent   text := nullif(trim(meta ->> 'privacy_consent_version'), '');
  v_role      public.user_role;
begin
  select allowed_email_domain into domain from public.app_config;

  if new.email is null or lower(split_part(new.email, '@', 2)) <> lower(domain) then
    raise exception 'email_domain_not_allowed'
      using hint = format('Sign up with your @%s account.', domain);
  end if;

  if provider = 'email' and v_consent is null then
    raise exception 'privacy_consent_required'
      using hint = 'Agree to the Privacy Notice to create an account.';
  end if;

  local_part := split_part(new.email, '@', 1);

  v_sr_code := nullif(trim(meta ->> 'sr_code'), '');
  if v_sr_code is null and local_part ~ '^[A-Za-z0-9-]{3,32}$' then
    v_sr_code := local_part;
  end if;

  v_name := coalesce(
    nullif(trim(meta ->> 'full_name'), ''),
    nullif(trim(meta ->> 'name'), ''),
    local_part
  );

  if nullif(trim(meta ->> 'referral_code'), '') is not null then
    select p.id into v_referrer
    from public.profiles p
    where p.referral_code = upper(trim(meta ->> 'referral_code'));
  end if;

  select g.role into v_role from public.role_grants g where g.email = lower(new.email);

  insert into public.profiles (
    id, sr_code, full_name, section, program, referred_by,
    privacy_consent_version, privacy_consented_at, role
  )
  values (
    new.id,
    v_sr_code,
    v_name,
    nullif(trim(meta ->> 'section'), ''),
    nullif(trim(meta ->> 'program'), ''),
    v_referrer,
    v_consent,
    case when v_consent is not null then now() end,
    coalesce(v_role, 'student')
  );

  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- Listing (or changing) a grant for someone who already has an account
-- applies it now, instead of waiting for a sign-up that already happened.
create function public.apply_role_grant()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles p
  set role = new.role
  from auth.users u
  where u.id = p.id and lower(u.email) = new.email;
  return new;
end;
$$;

revoke execute on function public.apply_role_grant() from public, anon, authenticated;

create trigger on_role_grant_saved
  after insert or update on public.role_grants
  for each row execute function public.apply_role_grant();
