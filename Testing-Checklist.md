# Testing checklist and current verification status

## Tests performed while packaging
- [ ] Production build: NOT RUN in this environment (Node/npm dependency installation unavailable here).
- [x] Required source/config files generated.
- [x] SQL files and edge function source files generated.
- [x] No wallet-related schema or UI functionality intentionally included.
- [x] Secret placeholders are not populated with real credentials.

## Must be tested by owner before live launch
- [ ] `npm install` and `npm run build` on Node 20+
- [ ] Registration, email confirmation, login and logout on deployed Supabase project
- [ ] RLS: customer A cannot read customer B's profile/orders/receipts
- [ ] Customer cannot insert/update admin role
- [ ] First admin bootstrap only for owner's verified email
- [ ] Admin-only views and management pages (admin UI still requires development)
- [ ] Transaction insert and history
- [ ] Paystack test checkout, webhook signature rejection, amount mismatch rejection
- [ ] Duplicate webhook does not duplicate payment or fulfilment
- [ ] Monnify sandbox after adapter implementation
- [ ] VTU provider sandbox after provider adapter implementation
- [ ] Mobile and desktop layout on real devices
- [ ] Accessibility, error handling, privacy/terms and refund workflows
- [ ] Independent security review before live payments

Important: The current frontend is an initial functional foundation, not a fully production-ready VTU platform. Payment checkout is not yet connected to the service form, no provider fulfilment worker exists, and a full admin management interface remains to be implemented. Do not accept live orders until these gaps are closed.
