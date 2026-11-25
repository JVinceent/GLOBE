-- B1 — Privacy consent (BACKEND.md §8.1, RA 10173).
--
-- Records which Privacy Notice version a student agreed to, and when.
-- Email/password (SR Code) sign-ups without consent are rejected server-side,
-- so a modified client can't skip the checkbox. Google sign-ups consent in
-- the first-sign-in completion step instead (B1, Google part).
-- Additive change only (CLAUDE.md rule 8).

alter table public.profiles
  add column privacy_consent_version text,
  add column privacy_consented_at    timestamptz;

comment on column public.profiles.privacy_consent_version is
  'Privacy Notice version the user agreed to (matches lib/content/privacy_notice.dart).';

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

  insert into public.profiles (
    id, sr_code, full_name, section, program, referred_by,
    privacy_consent_version, privacy_consented_at
  )
  values (
    new.id,
    v_sr_code,
    v_name,
    nullif(trim(meta ->> 'section'), ''),
    nullif(trim(meta ->> 'program'), ''),
    v_referrer,
    v_consent,
    case when v_consent is not null then now() end
  );

  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;
