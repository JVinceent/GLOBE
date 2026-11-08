-- B1 (Google part) — first-sign-in completion (BACKEND.md §3.6).
--
-- A Google sign-up carries no section/program and no Privacy Notice consent
-- (the trigger only demands consent for email/password sign-ups, and
-- signInWithIdToken can't send metadata). Right after the first Google
-- sign-in the app asks for section + program under a "you agree to the
-- Privacy Notice" line and calls this, which records all three together,
-- with the server's clock for the consent time.
--
-- Rejects: 42501 not signed in; invalid_profile (blank section/program or
-- version). Additive change only (CLAUDE.md rule 8).

create function public.complete_profile(p_section text, p_program text, p_consent_version text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '42501';
  end if;
  if nullif(trim(p_section), '') is null
     or nullif(trim(p_program), '') is null
     or nullif(trim(p_consent_version), '') is null then
    raise exception 'invalid_profile';
  end if;

  update public.profiles
  set section = trim(p_section),
      program = trim(p_program),
      privacy_consent_version = trim(p_consent_version),
      privacy_consented_at = now(),
      updated_at = now()
  where id = v_uid;
end;
$$;

revoke execute on function public.complete_profile(text, text, text) from public, anon;
grant execute on function public.complete_profile(text, text, text) to authenticated;
