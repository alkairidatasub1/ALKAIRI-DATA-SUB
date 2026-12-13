# Environment variables

## Public browser variables
- `VITE_SUPABASE_URL`: Supabase project URL (Dashboard > Project Settings > API).
- `VITE_SUPABASE_ANON_KEY`: Supabase publishable/anon key. RLS must protect every table.

## Private server-side secrets
Set with `supabase secrets set NAME=value`:
- `PAYSTACK_SECRET_KEY`: Paystack secret key. Never share or commit.
- `MONNIFY_API_KEY`, `MONNIFY_SECRET_KEY`, `MONNIFY_CONTRACT_CODE`: Monnify credentials; unused until adapter is implemented.
- `VTU_API_BASE_URL`, `VTU_API_KEY`, `VTU_API_SECRET`: selected VTU provider credentials; unused until adapter is implemented.
- `APP_BASE_URL`: deployed frontend URL used in payment return configuration and CORS.
- `INTERNAL_FUNCTION_SECRET`: reserved for a future authenticated internal worker; not currently used.

`PAYSTACK_WEBHOOK_SECRET` is included as an optional environment placeholder in `.env.example`; this implementation verifies Paystack webhook HMAC using `PAYSTACK_SECRET_KEY`, per Paystack's standard signature method. Do not set a second secret unless your provider documentation requires it.

Never commit `.env`, `.env.local`, service-role keys or private credentials. `.env.example` contains placeholders only.
