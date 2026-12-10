-- Securely create a host-owned draft listing and its first bookable unit.
create or replace function public.create_listing_draft(
  p_title text,
  p_category text,
  p_privacy_type text default 'entire_place',
  p_locality text default null,
  p_max_guests smallint default 2,
  p_base_price numeric default 0,
  p_currency text default 'ZMW'
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_listing_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not exists (
    select 1 from public.host_profiles hp
    where hp.user_id = v_user_id
      and hp.onboarding_status in ('in_progress','pending_review','approved')
  ) then
    raise exception 'Host onboarding must be started first' using errcode = '42501';
  end if;

  if p_title is null or char_length(trim(p_title)) < 5 or char_length(trim(p_title)) > 50 then
    raise exception 'Title must be between 5 and 50 characters' using errcode = '22023';
  end if;
  if p_max_guests < 1 or p_max_guests > 50 then
    raise exception 'Guest capacity must be between 1 and 50' using errcode = '22023';
  end if;
  if p_base_price < 0 then
    raise exception 'Price cannot be negative' using errcode = '22023';
  end if;
  if p_currency !~ '^[A-Z]{3}$' then
    raise exception 'Currency must be a three-letter code' using errcode = '22023';
  end if;

  insert into public.listings (
    host_id, title, category, privacy_type, locality,
    max_guests, base_price, currency, status
  )
  values (
    v_user_id, trim(p_title), p_category, p_privacy_type, nullif(trim(p_locality),''),
    p_max_guests, p_base_price, p_currency, 'draft'
  )
  returning id into v_listing_id;

  insert into public.listing_units (
    listing_id, name, max_guests, base_price, currency
  )
  values (
    v_listing_id,
    case when p_privacy_type = 'entire_place' then 'Entire accommodation' else 'Primary room' end,
    p_max_guests, p_base_price, p_currency
  );

  return v_listing_id;
end;
$$;

revoke all on function public.create_listing_draft(text,text,text,text,smallint,numeric,text) from public, anon;
grant execute on function public.create_listing_draft(text,text,text,text,smallint,numeric,text) to authenticated;
