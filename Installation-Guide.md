# Alkairi Data Sub — Installation in order

## A. On your computer
1. Extract `ALKAIRI-DATA-SUB-MAIN.zip`.
2. Open the extracted `ALKAIRI-DATA-SUB` folder.
3. Confirm `package.json` is directly inside this folder.
4. Install Node.js 20 LTS.
5. Open Terminal/Command Prompt in this folder.
6. Run `npm install`.
7. Copy `.env.example` to `.env.local`.
8. Open `.env.local` in a text editor. Add Supabase URL and publishable/anon key only.
9. Run `npm run dev` and open the local address printed in the terminal.
10. Run `npm run build` to make the production website in `dist/`.

## B. Supabase database
1. Open Supabase Dashboard and select your project.
2. Left menu > SQL Editor > New query.
3. Open `02-SUPABASE-DATABASE/01-INITIAL-DATABASE.sql` on your computer; copy all its contents into SQL Editor; click Run.
4. Repeat for `02-TABLES.sql`, `03-RELATIONSHIPS.sql`, `04-SECURITY-RLS.sql`, `05-DATABASE-FUNCTIONS.sql`, and `06-STORAGE-SETUP.sql`, in that order.
5. For your own administrator access: create an account using the website, verify it, then open `ADMIN-BOOTSTRAP-TEMPLATE.sql`, replace `YOUR_OWNER_EMAIL@example.com` with your exact email, and execute it in SQL Editor. Confirm the result lists only your account.
6. Authentication > URL Configuration: add your local and deployed site URLs to Redirect URLs.

## C. GitHub
1. Create a new private repository named `alkairi-data-sub`.
2. Upload the contents of the extracted project root. Do not upload the outer ZIP.
3. The root of the repository must show `package.json`, `index.html`, `src/`, `netlify.toml` and `README.md`.
4. Do not upload `.env.local`, `.env`, `node_modules/` or `dist/`.
5. Commit changes.

## D. Netlify
1. Netlify Dashboard > Add new site > Import an existing project > GitHub.
2. Authorise/select your private repository.
3. Build command: `npm run build`.
4. Publish directory: `dist`.
5. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` under Site configuration > Environment variables.
6. Deploy site. Open the Netlify URL and test registration/login.

## E. Edge Functions
1. Install Supabase CLI and Docker only if required by your local workflow. The project already contains the expected root `supabase/config.toml` and `supabase/functions/` layout.
2. In terminal: `supabase login`
3. `supabase link --project-ref YOUR_PROJECT_REF`
4. Deploy each function:
   `supabase functions deploy create-payment`
   `supabase functions deploy payment-status`
   `supabase functions deploy paystack-webhook`
5. Set secrets:
   `supabase secrets set PAYSTACK_SECRET_KEY=YOUR_TEST_SECRET APP_BASE_URL=https://YOUR_SITE.netlify.app`
6. Add webhook URL in Paystack test dashboard: `https://YOUR_PROJECT_REF.supabase.co/functions/v1/paystack-webhook`.
7. Test in test mode. Do not switch to live mode until security and end-to-end fulfilment tests pass.

## Important limitation
The supplied release is a working starter foundation, not a fully completed commercial VTU platform. Admin UI, full service-specific validation, Monnify adapter, VTU fulfilment worker, payment checkout button connection, receipts generation, support workflows and end-to-end tests remain. The included checklists identify these honestly. Credentials and official provider API documentation are required to complete those stages.
