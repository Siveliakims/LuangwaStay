-- LuangwaStay initial marketplace schema
-- Payment model: guests pay accommodation hosts directly.
-- LuangwaStay tracks payment evidence/status and host commission separately.
-- This migration intentionally does not create escrow or hold guest funds.

create extension if not exists pgcrypto;
create extension if not exists btree_gist;

create type public.account_role as enum ('guest', 'host', 'admin');
create type public.kyc_status as enum ('unverified', 'pending', 'verified', 'rejected');
create type public.host_onboarding_status as enum ('not_started', 'in_progress', 'pending_review', 'approved', 'rejected');
create type public.listing_status as enum ('draft', 'under_review', 'published', 'unlisted', 'suspended');
create type public.booking_status as enum ('pending', 'confirmed', 'declined', 'cancelled_guest', 'cancelled_host', 'completed', 'expired');
create type public.payment_status as enum ('not_required', 'awaiting_guest', 'proof_submitted', 'confirmed', 'rejected', 'refunded');
create type public.payment_method_type as enum ('mobile_money', 'bank_transfer', 'cash', 'card', 'other');
create type public.commission_status as enum ('unpaid', 'partially_paid', 'paid', 'waived', 'disputed');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  display_name text,
  avatar_url text,
  bio text,
  languages text[] not null default '{}',
  hometown text,
  preferred_currency char(3) not null default 'ZMW',
  preferred_language text not null default 'en',
  email_notifications boolean not null default true,
  sms_notifications boolean not null default false,
  push_notifications boolean not null default true,
  promotions_opt_in boolean not null default false,
  kyc_status public.kyc_status not null default 'unverified',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_currency_format check (preferred_currency ~ '^[A-Z]{3}$')
);

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.account_role not null,
  granted_at timestamptz not null default now(),
  granted_by uuid references auth.users(id) on delete set null,
  primary key (user_id, role)
);

create table public.host_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  host_type text not null default 'individual' check (host_type in ('individual','business')),
  business_name text,
  bio text,
  onboarding_status public.host_onboarding_status not null default 'not_started',
  response_rate numeric(5,2),
  average_response_minutes integer,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.host_private_details (
  user_id uuid primary key references public.host_profiles(user_id) on delete cascade,
  tax_id text,
  legal_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.host_payment_methods (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references public.host_profiles(user_id) on delete cascade,
  method_type public.payment_method_type not null,
  display_name text not null,
  instructions text,
  account_holder_name text,
  account_reference_encrypted text,
  currency char(3) not null default 'ZMW',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint host_payment_currency check (currency ~ '^[A-Z]{3}$')
);

create table public.listings (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  title varchar(50) not null,
  description text not null default '',
  category text not null check (category in ('lodge','guesthouse','hotel','villa','camp','hostel','apartment','cottage','other')),
  privacy_type text not null default 'entire_place' check (privacy_type in ('entire_place','private_room','shared_room')),
  country_code char(2) not null default 'ZM',
  region text,
  district text,
  locality text,
  approximate_latitude double precision,
  approximate_longitude double precision,
  max_guests smallint not null default 1 check (max_guests > 0),
  bedrooms smallint not null default 0 check (bedrooms >= 0),
  beds smallint not null default 1 check (beds > 0),
  bathrooms numeric(4,1) not null default 1 check (bathrooms > 0),
  currency char(3) not null default 'ZMW' check (currency ~ '^[A-Z]{3}$'),
  base_price numeric(12,2) not null check (base_price >= 0),
  weekend_price numeric(12,2) check (weekend_price is null or weekend_price >= 0),
  cleaning_fee numeric(12,2) not null default 0 check (cleaning_fee >= 0),
  extra_guest_fee numeric(12,2) not null default 0 check (extra_guest_fee >= 0),
  cancellation_policy text not null default 'moderate' check (cancellation_policy in ('flexible','moderate','strict')),
  instant_book boolean not null default false,
  minimum_nights smallint not null default 1 check (minimum_nights > 0),
  maximum_nights smallint check (maximum_nights is null or maximum_nights >= minimum_nights),
  check_in_from time,
  check_in_until time,
  check_out_time time,
  status public.listing_status not null default 'draft',
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint listing_latitude check (approximate_latitude is null or approximate_latitude between -90 and 90),
  constraint listing_longitude check (approximate_longitude is null or approximate_longitude between -180 and 180)
);

-- Exact street address and access instructions are deliberately isolated from public listing data.
create table public.listing_private_details (
  listing_id uuid primary key references public.listings(id) on delete cascade,
  street_address text not null,
  address_extra text,
  access_instructions text,
  wifi_name text,
  wifi_password text,
  host_contact_phone text,
  updated_at timestamptz not null default now()
);

create table public.listing_photos (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete cascade,
  storage_path text not null,
  caption text,
  room_tag text,
  display_order integer not null default 0,
  is_cover boolean not null default false,
  created_at timestamptz not null default now(),
  unique (listing_id, storage_path)
);

create unique index listing_one_cover_photo on public.listing_photos(listing_id) where is_cover;

create table public.amenities (
  slug text primary key,
  label text not null,
  category text not null default 'general',
  created_at timestamptz not null default now()
);

create table public.listing_amenities (
  listing_id uuid not null references public.listings(id) on delete cascade,
  amenity_slug text not null references public.amenities(slug) on delete restrict,
  primary key (listing_id, amenity_slug)
);

create table public.listing_units (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete cascade,
  name text not null,
  description text,
  max_guests smallint not null default 2 check (max_guests > 0),
  bedrooms smallint not null default 1 check (bedrooms >= 0),
  beds smallint not null default 1 check (beds > 0),
  bathrooms numeric(4,1) not null default 1 check (bathrooms > 0),
  base_price numeric(12,2) not null check (base_price >= 0),
  currency char(3) not null default 'ZMW' check (currency ~ '^[A-Z]{3}$'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, listing_id)
);

create table public.availability_blocks (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete cascade,
  unit_id uuid references public.listing_units(id) on delete cascade,
  start_date date not null,
  end_date date not null,
  reason text not null default 'unavailable',
  custom_nightly_price numeric(12,2) check (custom_nightly_price is null or custom_nightly_price >= 0),
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint availability_valid_range check (end_date > start_date)
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete restrict,
  unit_id uuid not null,
  host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  guest_id uuid not null references auth.users(id) on delete restrict,
  check_in date not null,
  check_out date not null,
  guests_count smallint not null check (guests_count > 0),
  nights integer generated always as (check_out - check_in) stored,
  currency char(3) not null check (currency ~ '^[A-Z]{3}$'),
  nightly_subtotal numeric(12,2) not null check (nightly_subtotal >= 0),
  cleaning_fee numeric(12,2) not null default 0 check (cleaning_fee >= 0),
  service_fee numeric(12,2) not null default 0 check (service_fee >= 0),
  discount_amount numeric(12,2) not null default 0 check (discount_amount >= 0),
  total_amount numeric(12,2) not null check (total_amount >= 0),
  platform_commission_rate numeric(6,3) not null check (platform_commission_rate >= 0 and platform_commission_rate <= 100),
  platform_commission_amount numeric(12,2) not null check (platform_commission_amount >= 0),
  host_net_amount numeric(12,2) not null check (host_net_amount >= 0),
  status public.booking_status not null default 'pending',
  payment_status public.payment_status not null default 'awaiting_guest',
  guest_message text,
  host_response_note text,
  hold_expires_at timestamptz,
  confirmed_at timestamptz,
  cancelled_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint booking_valid_dates check (check_out > check_in),
  constraint booking_amounts_reconcile check (abs(total_amount - (nightly_subtotal + cleaning_fee + service_fee - discount_amount)) < 0.02),
  constraint booking_host_net_reconcile check (abs(host_net_amount - total_amount) < 0.02),
  constraint booking_unit_belongs_to_listing foreign key (unit_id, listing_id) references public.listing_units(id, listing_id) on delete restrict,
  constraint booking_no_overlapping_active_dates exclude using gist (
    unit_id with =,
    daterange(check_in, check_out, '[)') with &&
  ) where (status in ('pending','confirmed'))
);

create index bookings_guest_dates_idx on public.bookings(guest_id, check_in desc);
create index bookings_host_dates_idx on public.bookings(host_id, check_in desc);
create index bookings_listing_dates_idx on public.bookings(listing_id, check_in, check_out);
create index listings_public_search_idx on public.listings(status, country_code, region, district);
create index listings_host_idx on public.listings(host_id, created_at desc);
create index availability_listing_dates_idx on public.availability_blocks(listing_id, start_date, end_date);

create table public.booking_payment_records (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete restrict,
  payer_id uuid not null references auth.users(id) on delete restrict,
  payee_host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  payment_method_id uuid references public.host_payment_methods(id) on delete set null,
  method_type public.payment_method_type not null,
  amount numeric(12,2) not null check (amount > 0),
  currency char(3) not null check (currency ~ '^[A-Z]{3}$'),
  provider_reference text,
  proof_storage_path text,
  status public.payment_status not null default 'proof_submitted',
  submitted_at timestamptz not null default now(),
  confirmed_at timestamptz,
  confirmed_by uuid references auth.users(id) on delete set null,
  host_note text
);

create table public.host_commission_ledger (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete restrict,
  host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  currency char(3) not null check (currency ~ '^[A-Z]{3}$'),
  commission_rate numeric(6,3) not null check (commission_rate >= 0 and commission_rate <= 100),
  amount_due numeric(12,2) not null check (amount_due >= 0),
  amount_paid numeric(12,2) not null default 0 check (amount_paid >= 0),
  status public.commission_status not null default 'unpaid',
  due_at timestamptz,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  constraint commission_not_overpaid check (amount_paid <= amount_due)
);

create table public.host_commission_payments (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  amount numeric(12,2) not null check (amount > 0),
  currency char(3) not null check (currency ~ '^[A-Z]{3}$'),
  method_type public.payment_method_type not null,
  provider_reference text,
  proof_storage_path text,
  status text not null default 'submitted' check (status in ('submitted','confirmed','rejected')),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references auth.users(id) on delete set null
);

create table public.wishlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  is_shared boolean not null default false,
  share_token uuid unique default gen_random_uuid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.wishlist_items (
  id uuid primary key default gen_random_uuid(),
  wishlist_id uuid not null references public.wishlists(id) on delete cascade,
  listing_id uuid not null references public.listings(id) on delete cascade,
  note text,
  created_at timestamptz not null default now(),
  unique (wishlist_id, listing_id)
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete cascade,
  booking_id uuid references public.bookings(id) on delete set null,
  guest_id uuid not null references auth.users(id) on delete cascade,
  host_id uuid not null references public.host_profiles(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (listing_id, guest_id, booking_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete restrict,
  content text not null check (char_length(content) between 1 and 5000),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index messages_conversation_created_idx on public.messages(conversation_id, created_at);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete restrict,
  reviewer_id uuid not null references auth.users(id) on delete restrict,
  listing_id uuid not null references public.listings(id) on delete restrict,
  target_host_id uuid not null references public.host_profiles(user_id) on delete restrict,
  rating_overall smallint not null check (rating_overall between 1 and 5),
  rating_cleanliness smallint check (rating_cleanliness between 1 and 5),
  rating_accuracy smallint check (rating_accuracy between 1 and 5),
  rating_checkin smallint check (rating_checkin between 1 and 5),
  rating_communication smallint check (rating_communication between 1 and 5),
  rating_location smallint check (rating_location between 1 and 5),
  rating_value smallint check (rating_value between 1 and 5),
  public_comment text,
  private_note text,
  host_reply text,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (booking_id, reviewer_id)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null,
  title text not null,
  body text,
  data jsonb not null default '{}',
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}',
  created_at timestamptz not null default now()
);

-- Updated-at trigger helper.
create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at before update on public.profiles
for each row execute function public.set_updated_at();
create trigger host_profiles_set_updated_at before update on public.host_profiles
for each row execute function public.set_updated_at();
create trigger listings_set_updated_at before update on public.listings
for each row execute function public.set_updated_at();
create trigger listing_units_set_updated_at before update on public.listing_units
for each row execute function public.set_updated_at();
create trigger wishlists_set_updated_at before update on public.wishlists
for each row execute function public.set_updated_at();

-- Create a guest profile and guest role on signup. Elevated roles are never taken from user metadata.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'));
  insert into public.user_roles (user_id, role) values (new.id, 'guest');
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Public catalogue access exposes only published listing fields, never exact address or host contact details.
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.host_profiles enable row level security;
alter table public.host_payment_methods enable row level security;
alter table public.host_private_details enable row level security;
alter table public.listings enable row level security;
alter table public.listing_private_details enable row level security;
alter table public.listing_photos enable row level security;
alter table public.amenities enable row level security;
alter table public.listing_amenities enable row level security;
alter table public.listing_units enable row level security;
alter table public.availability_blocks enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_payment_records enable row level security;
alter table public.host_commission_ledger enable row level security;
alter table public.host_commission_payments enable row level security;
alter table public.wishlists enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.reviews enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles_select_self" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "profiles_update_self" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy "roles_select_self" on public.user_roles for select to authenticated using (user_id = (select auth.uid()));
-- Role grants/revocations are server-controlled; no client insert/update/delete policies.

create policy "host_profiles_select_owner" on public.host_profiles for select to authenticated using (user_id = (select auth.uid()));
create policy "host_private_details_owner_read" on public.host_private_details for select to authenticated using (user_id = (select auth.uid()));
-- Host onboarding mutations will be performed through validated server functions; no direct client write policy.

create policy "host_payment_methods_select_owner" on public.host_payment_methods for select to authenticated using (host_id = (select auth.uid()));
-- Host payout/payment instructions are private; write operations will be mediated by server functions.

create policy "listings_public_read" on public.listings for select to anon, authenticated using (status = 'published');
create policy "listings_host_read" on public.listings for select to authenticated using (host_id = (select auth.uid()));
-- Listing creation and updates will be enabled through host-ownership-checked server functions.

create policy "listing_private_details_host_read" on public.listing_private_details for select to authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.host_id = (select auth.uid()))
);
create policy "listing_private_details_confirmed_guest_read" on public.listing_private_details for select to authenticated using (
  exists (
    select 1 from public.bookings b
    where b.listing_id = listing_id and b.guest_id = (select auth.uid())
      and b.status = 'confirmed'
      and current_date >= b.check_in - 1
      and current_date <= b.check_out
  )
);

create policy "listing_photos_public_read" on public.listing_photos for select to anon, authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.status = 'published')
);
create policy "listing_photos_host_read" on public.listing_photos for select to authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.host_id = (select auth.uid()))
);

create policy "amenities_public_read" on public.amenities for select to anon, authenticated using (true);
create policy "listing_amenities_public_read" on public.listing_amenities for select to anon, authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.status = 'published')
);
create policy "listing_units_public_read" on public.listing_units for select to anon, authenticated using (
  is_active and exists (select 1 from public.listings l where l.id = listing_id and l.status = 'published')
);
create policy "listing_units_host_read" on public.listing_units for select to authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.host_id = (select auth.uid()))
);

create policy "availability_public_read" on public.availability_blocks for select to anon, authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.status = 'published')
);
create policy "availability_host_read" on public.availability_blocks for select to authenticated using (
  exists (select 1 from public.listings l where l.id = listing_id and l.host_id = (select auth.uid()))
);

create policy "bookings_guest_read" on public.bookings for select to authenticated using (guest_id = (select auth.uid()));
create policy "bookings_host_read" on public.bookings for select to authenticated using (host_id = (select auth.uid()));
-- Booking writes and status transitions are RPC-only to protect prices, commission snapshots and date locks.

create policy "booking_payment_guest_read" on public.booking_payment_records for select to authenticated using (payer_id = (select auth.uid()));
create policy "booking_payment_host_read" on public.booking_payment_records for select to authenticated using (payee_host_id = (select auth.uid()));
-- Payment submissions/confirmation are RPC-only; a host's confirmation is recorded with an audit trail.

create policy "commission_host_read" on public.host_commission_ledger for select to authenticated using (host_id = (select auth.uid()));
create policy "commission_payments_host_read" on public.host_commission_payments for select to authenticated using (host_id = (select auth.uid()));

create policy "wishlists_owner_all" on public.wishlists for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "wishlist_items_owner_all" on public.wishlist_items for all to authenticated using (
  exists (select 1 from public.wishlists w where w.id = wishlist_id and w.user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.wishlists w where w.id = wishlist_id and w.user_id = (select auth.uid()))
);

create policy "conversations_participant_read" on public.conversations for select to authenticated using (
  guest_id = (select auth.uid()) or host_id = (select auth.uid())
);
create policy "messages_participant_read" on public.messages for select to authenticated using (
  exists (
    select 1 from public.conversations c where c.id = conversation_id
      and (c.guest_id = (select auth.uid()) or c.host_id = (select auth.uid()))
  )
);
-- Message creation and read-receipt updates will use participant-checked RPC functions.

create policy "reviews_public_read" on public.reviews for select to anon, authenticated using (published = true);
create policy "reviews_reviewer_read" on public.reviews for select to authenticated using (reviewer_id = (select auth.uid()));
create policy "notifications_owner_read" on public.notifications for select to authenticated using (user_id = (select auth.uid()));
create policy "audit_logs_admin_read" on public.audit_logs for select to authenticated using (
  exists (select 1 from public.user_roles r where r.user_id = (select auth.uid()) and r.role = 'admin')
);

-- Limit direct table access; future writes go through narrowly scoped RPCs.
revoke all on public.user_roles from anon, authenticated;
grant select on public.user_roles to authenticated;
revoke insert, update, delete on public.bookings, public.booking_payment_records,
  public.host_commission_ledger, public.host_commission_payments,
  public.conversations, public.messages, public.reviews, public.audit_logs
from anon, authenticated;

grant select on public.listings, public.listing_photos, public.listing_amenities,
  public.amenities, public.listing_units, public.availability_blocks,
  public.reviews to anon, authenticated;
grant select on public.host_profiles to authenticated;
grant select on public.host_private_details to authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, display_name, avatar_url, bio, languages, hometown,
  preferred_currency, preferred_language, email_notifications, sms_notifications,
  push_notifications, promotions_opt_in) on public.profiles to authenticated;
grant select on public.wishlists, public.wishlist_items to authenticated;
grant insert, update, delete on public.wishlists, public.wishlist_items to authenticated;
grant select on public.bookings, public.booking_payment_records,
  public.host_commission_ledger, public.host_commission_payments,
  public.conversations, public.messages, public.notifications to authenticated;

-- Seed only generic amenity definitions; no fake accommodation listings are inserted.
insert into public.amenities (slug, label, category) values
  ('wifi','Wi-Fi','connectivity'),
  ('pool','Swimming pool','facilities'),
  ('air-conditioning','Air conditioning','comfort'),
  ('kitchen','Kitchen','facilities'),
  ('free-parking','Free parking','transport'),
  ('backup-power','Backup power / solar','safety'),
  ('hot-water','Hot water','comfort'),
  ('restaurant','On-site restaurant','food'),
  ('bar','Bar','food'),
  ('laundry','Laundry','services'),
  ('airport-transfer','Airport transfer','transport'),
  ('security','24-hour security','safety'),
  ('first-aid-kit','First aid kit','safety'),
  ('fire-extinguisher','Fire extinguisher','safety')
on conflict (slug) do nothing;
