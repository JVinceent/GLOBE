-- Read the caller's referrals without exposing other users' profiles or emails.
create function public.my_referral_overview()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with credits as (
    select r.user_id as invitee_id, sum(l.delta) as points
    from public.points_ledger l
    join public.requests r on r.id = l.request_id
    where l.user_id = (select auth.uid()) and l.reason = 'referral' and l.delta > 0
    group by r.user_id
  ), referrals as (
    select
      case when position('@' in u.email) > 1
        then left(u.email, 1) || '*****@' || split_part(u.email, '@', 2)
      end as masked_email,
      p.created_at,
      u.email_confirmed_at is not null as joined,
      coalesce(c.points, 0) as points
    from public.profiles p
    join auth.users u on u.id = p.id
    left join credits c on c.invitee_id = p.id
    where p.referred_by = (select auth.uid())
  )
  select jsonb_build_object(
    'joined', count(*) filter (where joined),
    'points_earned', coalesce(sum(points), 0),
    'recent', coalesce(jsonb_agg(
      jsonb_build_object('masked_email', masked_email, 'created_at', created_at, 'completed', points > 0)
      order by created_at desc
    ), '[]'::jsonb)
  )
  from referrals;
$$;

revoke execute on function public.my_referral_overview() from public, anon;
grant execute on function public.my_referral_overview() to authenticated;
