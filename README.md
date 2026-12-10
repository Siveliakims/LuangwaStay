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
