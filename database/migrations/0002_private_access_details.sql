-- Separate post-confirmation location details from arrival-day access credentials.
-- Exact address/contact become available once the reservation is confirmed.
-- Wi-Fi and access instructions unlock 24 hours before check-in.

alter table public.listing_private_details
  drop column if exists access_instructions,
  drop column if exists wifi_name,
  drop column if exists wifi_password;

drop policy if exists "listing_private_details_confirmed_guest_read" on public.listing_private_details;

create policy "listing_private_details_confirmed_guest_read"
on public.listing_private_details
for select to authenticated
using (
  exists (
    select 1 from public.bookings b
    where b.listing_id = public.listing_private_details.listing_id
      and b.guest_id = (select auth.uid())
      and b.status = 'confirmed'
  )
);

create table public.listing_access_details (
  listing_id uuid primary key references public.listings(id) on delete cascade,
  access_instructions text,
  wifi_name text,
  wifi_password text,
  updated_at timestamptz not null default now()
);

alter table public.listing_access_details enable row level security;

create policy "listing_access_details_host_read"
on public.listing_access_details
for select to authenticated
using (
  exists (
    select 1 from public.listings l
    where l.id = listing_id and l.host_id = (select auth.uid())
  )
);

create policy "listing_access_details_confirmed_guest_read"
on public.listing_access_details
for select to authenticated
using (
  exists (
    select 1 from public.bookings b
    where b.listing_id = public.listing_access_details.listing_id
      and b.guest_id = (select auth.uid())
      and b.status = 'confirmed'
      and now() >= (b.check_in::timestamp - interval '24 hours')
      and now() < (b.check_out::timestamp + interval '1 day')
  )
);

grant select on public.listing_private_details, public.listing_access_details to authenticated;
