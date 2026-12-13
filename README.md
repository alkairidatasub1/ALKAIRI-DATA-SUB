# Alkairi Data Sub

A React + TypeScript + Vite frontend backed by Supabase. Netlify hosts the static website. Supabase Auth, Postgres, RLS and Edge Functions provide the backend.

## Important design rules
- No customer wallet, wallet balance, funding, withdrawal or wallet-transfer features or tables exist.
- Customer payments are attached to individual orders.
- Never fulfil an order based on a browser redirect or frontend success state. Verify payment server-side first.
- Payment and VTU credentials are server-side secrets only.
- Provider-specific VTU fulfilment is intentionally disabled until the chosen provider's official API documentation and credentials are supplied.
- NIN/BVN handling must be performed only through appropriately authorised providers and in accordance with applicable Nigerian data-protection requirements. Do not collect identity documents unnecessarily.

## Requirements
- Node.js 20 LTS or newer
- npm
- Supabase project
- GitHub account
- Netlify account

## Run locally
1. Extract this project.
2. Open a terminal in the folder containing `package.json`.
3. Run `npm install`.
4. Copy `.env.example` to `.env.local`.
5. Add your Supabase project URL and publishable/anon key.
6. Run `npm run dev`.
7. Open the local URL printed by Vite.

Without Supabase environment values, the public marketing pages still load, but authentication and database operations show a configuration message.

## Build
Run `npm run build`. Netlify build command: `npm run build`. Publish directory: `dist`.

## Supabase SQL order
Run the files in `02-SUPABASE-DATABASE` in numerical order:
1. `01-INITIAL-DATABASE.sql`
2. `02-TABLES.sql`
3. `03-RELATIONSHIPS.sql`
4. `04-SECURITY-RLS.sql`
5. `05-DATABASE-FUNCTIONS.sql`
6. `06-STORAGE-SETUP.sql`

Each file is designed to be run once in order. If re-running, review SQL first; do not blindly rerun policies/triggers.

## Deploy Edge Functions
The deployable Supabase CLI structure is mirrored in the root `supabase/` folder. Install Supabase CLI, log in, link your project, then deploy:
`supabase functions deploy create-payment`
`supabase functions deploy paystack-webhook`
`supabase functions deploy payment-status`
Set secrets using `supabase secrets set NAME=value`. See `09-DOCUMENTATION/Payment-Setup.pdf`.

## First administrator
Create your own user through the normal signup page. In Supabase Dashboard > SQL Editor, run the one-time, owner-controlled SQL in `02-SUPABASE-DATABASE/ADMIN-BOOTSTRAP-TEMPLATE.sql` after replacing the email with the exact email you own. Keep this file private and do not expose admin promotion in the website. Then sign out and sign in again. This is a manual privileged database operation; never create a public admin signup route.

## Current implementation status
The current admin route (`/admin`) checks the signed-in user against the `user_roles` table and is intended as a read-only overview foundation. It is not yet the full administrator management dashboard. Customer dashboard statistics are based on the most recent transactions loaded, not complete all-time aggregates. Service request forms save pending records but do not initiate checkout. Receipts are not yet generated automatically.

## Current integration state
Paystack Edge Function scaffolding is included. Configure real credentials and test in Paystack test mode before live use. Monnify and VTU adapters are deliberately marked unconfigured; their API details must come from the selected provider's current official documentation. Do not assume successful live integration.

## Security and launch checklist
- Enable email confirmation and configure Auth redirect URLs in Supabase.
- Run all SQL in order and verify RLS.
- Set Edge Function secrets; never commit `.env.local`.
- Configure Paystack webhook URL to the deployed `paystack-webhook` function.
- Confirm the webhook signature and server-side verification before fulfilment.
- Configure a VTU provider sandbox and idempotency support before enabling fulfilment.
- Obtain legal review for NIN/BVN services and privacy/consent requirements.
- Configure support contact, pricing, terms, privacy policy and refund policy before public launch.
