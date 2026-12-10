-- Correctly correlate booking policies to the outer detail rows.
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

drop policy if exists "listing_access_details_confirmed_guest_read" on public.listing_access_details;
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
