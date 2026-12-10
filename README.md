# LuangwaStay

A real accommodation marketplace for discovering and booking lodges, guesthouses, camps and other stays, beginning in the South Luangwa region.

## Product direction

LuangwaStay follows a unified-account model:
- Guests can discover stays, manage reservations, message hosts and maintain wishlists.
- Hosts use the same account and activate host tools through onboarding.
- Administrators moderate the marketplace and oversee platform operations.

## Payment model

**Direct guest-to-host payment.** Guests pay accommodation providers directly. LuangwaStay records booking/payment states and separately tracks the host's platform commission payable to LuangwaStay. The platform does not hold guest funds and does not claim to provide escrow.

## Technology

- Next.js App Router, React and TypeScript
- Tailwind CSS and Lucide icons
- Supabase PostgreSQL, Auth, Storage and Row Level Security
- Payment-provider integrations will be added only after regional provider and settlement requirements are verified.

## Local development

1. Install Node.js 20.9+.
2. Run `npm install`.
3. Copy `.env.example` to `.env.local` and add the Supabase project URL and anon/publishable key.
4. Run `npm run dev`.

Never put a Supabase service-role key in browser-exposed environment variables.

## Delivery status

The initial repository foundation and database migration are being established in phases. Do not treat the project as production-ready until authentication, authorization, booking concurrency, payment confirmation, operational monitoring and deployment have been tested.

## Current implementation milestone

Validation workflow: typecheck, lint and production build are configured in GitHub Actions.

- Next.js App Router foundation and LuangwaStay visual system.
- Supabase browser/server clients and session-refresh middleware.
- Email/password, Google OAuth and SMS OTP sign-in flows (provider credentials and dashboard settings are still required).
- Unified guest/host role model with secure host-onboarding RPC.
- Initial listing draft creation flow.
- Public stay discovery reads published listings only.
- PostgreSQL schema with RLS on every public table, unit-level date-overlap protection, and separate privacy rules for confirmed-booking address details and arrival-day access details.
- Direct guest-to-host payment records and a separate host commission ledger.

The application is under active development. Booking creation/approval RPCs, payment-proof workflow, complete listing wizard, messaging, guest/host dashboards, admin tooling, storage policies, and end-to-end security tests remain to be implemented before production use.
