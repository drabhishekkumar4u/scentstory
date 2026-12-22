# Deployment and submission handoff

## Current state

- `npm test`: 10 passed, 0 failed.
- `npm run build`: passed; production files are in `dist/`.
- The local storefront was opened successfully at `http://127.0.0.1:5173/`.
- Supabase project `nkpqaykmbsjorwzpyluy` is provisioned, `supabase/schema.sql` completed successfully, and a database query verified 25 seeded products.
- The local ignored `.env.local` and GitHub Actions repository secrets are configured with the browser-safe project URL and publishable key. The local production build passes with these values.
- Live registration/login, RLS, per-user persistence, checkout transactions, stock reduction and admin operations remain unverified end to end. Checkout is simulated and no real payment is processed.
- Public GitHub repository: `https://github.com/drabhishekkumar4u/scentstory` (public source tree verified while signed out).
- Public GitHub Pages demonstration: `https://drabhishekkumar4u.github.io/scentstory/` (Actions build/test/deploy succeeded; storefront loaded while signed out with demo-only disclosure visible).
- Pages is configured to use GitHub Actions. Hosted workflow: `https://github.com/drabhishekkumar4u/scentstory/actions/runs/50354600624` (attempt 2 succeeded).
- The assignment email says to submit a public GitHub repo and public live URL through its Google Form by 8:00 PM IST. It does not describe email as a submission route.

## 1. Configured backend and outstanding smoke tests

The Supabase project has been created and the schema/seed applied. The local `.env.local` is ignored by Git. For another environment, obtain that project's Project URL and browser-safe publishable key and add:

```powershell
Copy-Item .env.example .env.local
```

Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env.local`. The GitHub Actions repository secrets with these names are configured for the Pages workflow. Never put a service-role key or OpenAI key in a `VITE_` variable. Restart the dev server and verify shopper registration, sign-in, cart persistence, checkout, selected-size stock reduction, order history, and admin add/edit with two separate user accounts. To grant admin, register the trusted account and follow the final commented SQL instruction in `supabase/schema.sql`.

The schema and seed are configured. The interactive multi-user paths are not yet end-to-end verified, so do not represent them as production-tested.

## 2. GitHub Pages deployment

The Pages workflow reads the two repository secrets and builds with Supabase configured. After the workflow succeeds, verify the public site and account/order paths before claiming those flows pass. To repeat the build locally:

```powershell
npm run build
```

The production files are in `dist/`; pushes to `main` run the repository Pages workflow. Read [DEMO_GUIDE.md](DEMO_GUIDE.md) for the walkthrough.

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

## 4. Repository and deployment status

The approved public repository already exists and contains the project source. It was populated through GitHub's authenticated file API after the local Git credential helper failed. Local Git push may still require fixing the credential helper; no additional `gh repo create` is needed.

```powershell
git status
git log -3 --oneline
```

Public changes are already present in the repository. For future source edits, review `git status`, commit the changes, and push to `main` using an authenticated Git client; the GitHub Actions workflow will run tests/build and publish the Pages demo. The current local Git credential helper failed in this environment, so use GitHub's authenticated interface or repair Git credentials before a local push.

## 5. Submit the form

Open the submission form linked in the Masai assignment email. It requires the signed-in email (or the checkbox to record it), **Your name** (select `Dr Abhishek Kumar Ramadhin`), **GitHub repo URL (public)**, **Live URL (public, opens with no password)**, and a required confirmation checkbox that the repo is public and live URL works in private/incognito. Repeat the public check after the new Pages workflow succeeds. Disclose that checkout is simulated and live account/order flows have not yet been end-to-end verified.

## Remaining handoff item

The brief requests Claude Code session exports under `logs/`. The original build was completed in Codex, so it has no Claude Code export. Repair step 2 (perfume photos) has a genuine `/export` in `logs/02-photos-transcript.md`. The export for repair step 1 is still missing; add it before submitting if it can be exported from where that session ran. `logs/TEST_RESULTS.md` records the actual local QA results and blockers; it is not a substitute for the requested Claude export.

