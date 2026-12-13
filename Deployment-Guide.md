# Netlify deployment
1. Push the complete project root (the folder containing `package.json`, `index.html`, `src/` and `netlify.toml`) to a private GitHub repository.
2. Netlify Dashboard > Add new site > Import an existing project > GitHub.
3. Select the repository and production branch.
4. Build command: `npm run build`.
5. Publish directory: `dist`.
6. Add environment variables under Site configuration > Environment variables:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
7. Deploy. Open the generated Netlify URL.
8. Supabase Dashboard > Authentication > URL Configuration: add the Netlify URL to Site URL and Redirect URLs.
9. For future changes, commit and push to GitHub; Netlify rebuilds automatically.

Only VITE_ variables are public browser config. Never place payment secrets or service-role keys in Netlify's frontend build variables. Put those in Supabase Edge Function secrets.
