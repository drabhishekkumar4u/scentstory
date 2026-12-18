# Deployment and submission handoff

## Current state

- `npm test`: 10 passed, 0 failed.
- `npm run build`: passed; production files are in `dist/`.
- The local storefront was opened successfully at `http://127.0.0.1:5173/`.
- README and [DEMO_GUIDE.md](DEMO_GUIDE.md) label and explain browser-local demonstration mode; Supabase is not configured.
- No Supabase project URL or anon key was available. Real authentication, per-user persistence, RLS and order transactions are not live-verified.
- A local Git repository exists on `main` with a source commit. The public repository is `https://github.com/drabhishekkumar4u/scentstory`; source push and live deployment are still pending. Do not present a local address as a public URL.
- GitHub CLI and Vercel CLI are unavailable; the GitHub site in the checked browser is signed out. No existing hosting destination for this project was verified.
- The assignment email says to submit a public GitHub repo and public live URL through its Google Form by 8:00 PM IST. It does not describe email as a submission route.

## 1. Configure the required backend

Create a Supabase project and run `supabase/schema.sql` in its SQL Editor. In the project settings, obtain the Project URL and browser-safe anon/publishable key. From PowerShell in this folder:

```powershell
Copy-Item .env.example .env.local
```

Edit `.env.local` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. Never put a service-role key or OpenAI key in a `VITE_` variable. Restart the dev server and verify shopper registration, sign-in, cart persistence, checkout, selected-size stock reduction, order history, and admin add/edit with two separate user accounts. To grant admin, follow the final commented SQL instruction in `supabase/schema.sql`.

Without this backend setup, the site is local demo mode only and must not be represented as a production multi-user store.

## 2. Static demo hosting without Supabase (demonstration only)

The frontend can be statically hosted without Supabase, but it remains browser-local: accounts, cart, orders and reviews are not shared, and the demo admin selector is not authorization. Do not claim multi-user functionality. If an already-authenticated static host and a suitable site/domain are available, build the site and upload the **contents** of `dist/` to that site's web root:

```powershell
npm run build
```

The production files are in `dist/`. A public host/domain and account are not verified in this workspace, so this is an instruction only; no site is deployed. Read [DEMO_GUIDE.md](DEMO_GUIDE.md) for the local walkthrough.

## 3. Production deployment with Supabase (Vercel example)

After the Supabase values are configured and smoke-tested:

```powershell
npm ci
npm test
npm run build
npx vercel
npx vercel --prod
```

During Vercel setup choose Vite (or configure build command `npm run build` and output directory `dist`). Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Vercel Project Settings → Environment Variables for Production, then redeploy. Configure the deployed URL in Supabase Auth → URL Configuration (Site URL and allowed redirect URLs). Verify signup/login and order flow on the public URL. The commands above are instructions only; no deployment was run.

## 4. Create and publish the GitHub repository

Only after owner approval to publish, from this folder:

```powershell
git add README.md PLAN.md SUBMISSION.md logs src supabase test index.html package.json package-lock.json vite.config.js .gitignore .env.example
git status
git commit -m "Complete ScentStory perfume storefront"
gh repo create scentstory --public --source . --remote origin --push
```

Before publishing, confirm `git status` contains no `.env.local`, secrets, `node_modules`, or `dist`. `.gitignore` excludes those environment/build folders. If GitHub CLI is unavailable, create an empty public repository on GitHub and use:

```powershell
git remote add origin https://github.com/YOUR_USERNAME/scentstory.git
git push -u origin HEAD
```

Replace `YOUR_USERNAME` with the actual account; do not use the placeholder literally.
If Git reports missing author identity, set the correct local `user.name` and `user.email` first.

## 5. Submit the form

Open the submission form linked in the Masai assignment email. It requires the signed-in email (or the checkbox to record it), **Your name** (select `Dr Abhishek Kumar Ramadhin`), **GitHub repo URL (public)**, **Live URL (public, opens with no password)**, and a required confirmation checkbox that the repo is public and the live URL works in a private/incognito window. Submit only actual public URLs. Do not submit `localhost`, an unpushed repository, or a password-protected preview. The form link is in the email titled **“Evaluation 1: Your project brief (ScentStory)”** from Abdul.

## Remaining handoff item

The brief requests Claude Code session exports under `logs/`. This implementation was completed in Codex, and no Claude Code `/export` transcript is available. `logs/TEST_RESULTS.md` records the actual local QA results and blockers; it is not a substitute for the requested Claude export.

