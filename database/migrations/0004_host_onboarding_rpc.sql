-- Host onboarding is initiated through a trusted RPC.
-- Clients cannot directly grant roles or edit host verification/onboarding status.

create or replace function public.start_host_onboarding(
  p_host_type text default 'individual',
  p_business_name text default null,
  p_bio text default null
)
returns public.host_profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_host public.host_profiles;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if p_host_type not in ('individual', 'business') then
    raise exception 'Invalid host type' using errcode = '22023';
  end if;

  insert into public.host_profiles (user_id, host_type, business_name, bio, onboarding_status)
  values (v_user_id, p_host_type, nullif(trim(p_business_name), ''), nullif(trim(p_bio), ''), 'in_progress')
  on conflict (user_id) do update
    set host_type = excluded.host_type,
        business_name = excluded.business_name,
        bio = excluded.bio,
        onboarding_status = case
          when public.host_profiles.onboarding_status = 'approved' then 'approved'::public.host_onboarding_status
          else 'in_progress'::public.host_onboarding_status
        end,
        updated_at = now()
  returning * into v_host;

  insert into public.user_roles (user_id, role)
  values (v_user_id, 'host')
  on conflict (user_id, role) do nothing;

  return v_host;
end;
$$;

revoke all on function public.start_host_onboarding(text, text, text) from public, anon;
grant execute on function public.start_host_onboarding(text, text, text) to authenticated;
