# ScentStory

Masai Evaluation 1 perfume store. The assignment brief is linked in [the original ScentStory email](https://docs.google.com/document/d/1nENwbQTfRv12RjA4b8ye3IHX4I0aOMgUxijSQyqhlEw/view).

> **Backend configured; live account and order flows remain unverified.** The Supabase project is provisioned, the schema and 25-product seed are applied, and the local app plus GitHub Actions have browser-safe project configuration. Checkout is simulated and takes no payment. An administrator account must be explicitly promoted after registration. Do not claim remaining flows are production-verified.

## Submission details

- **Public demonstration:** https://drabhishekkumar4u.github.io/scentstory/ (GitHub Pages deployment succeeded and the page loaded in a logged-out browser session on 18 December 2026.)
- **Public source:** https://github.com/drabhishekkumar4u/scentstory
- **Limitations:** Supabase is configured, but registration/login, per-user persistence, stock reduction and admin operations have not yet been end-to-end tested. Checkout is simulated; no real payment is taken. AI features still require an OpenAI key and deployed Edge Functions.
- **Stack:** React 18, Vite 6, JavaScript, Lucide React, Supabase JS.
- **Database:** Supabase Postgres, Auth, Row Level Security and SQL functions. Local demo mode uses browser storage.
- **Beyond the minimum:** individual 2 ml samples, 3-sample discovery set, gift wrap/message, location-assisted city/PIN, review ratings, optional AI scent recommendations and AI review summaries.
- **Test checklist:** see [logs/TEST_RESULTS.md](logs/TEST_RESULTS.md). Local domain tests and production build are runnable; cloud Auth and order workflows still need end-to-end testing.
- **Deployment/submission handoff:** see [SUBMISSION.md](SUBMISSION.md) for exact gated steps and current blockers.
- **Local walkthrough:** see [DEMO_GUIDE.md](DEMO_GUIDE.md).
- **Security review:** see [logs/SECURITY_REVIEW.md](logs/SECURITY_REVIEW.md). `.env.local` is ignored by Git; the browser uses only Supabase's publishable key, never a service-role key.
- **Claude session exports:** see [logs/SESSION_AVAILABILITY.md](logs/SESSION_AVAILABILITY.md). Step 2 (perfume photos) has a genuine `/export` in [logs/02-photos-transcript.md](logs/02-photos-transcript.md). The step 1 export is missing, and the original Codex build has none.
- **Project coding guidance:** see [CLAUDE.md](CLAUDE.md). It is project documentation, not a session transcript.

## Run the application

Requirements: Node.js 20 or newer and npm.

~~~powershell
cd path\to\scentstory
npm ci
npm run dev
~~~

Open the local address Vite prints, normally http://localhost:5173.

## Test and build

~~~powershell
npm test
npm run build
npm run preview
~~~

## Local and connected modes

Without Supabase configuration the app runs with 25 sample perfumes and keeps accounts, cart, orders and reviews in this browser only. With the project URL and publishable key configured, the app uses Supabase Auth and the database. The configured project is seeded with 25 perfumes. Checkout remains a simulation. Follow [DEMO_GUIDE.md](DEMO_GUIDE.md) for the walkthrough.

## Configure Supabase

The Supabase project `nkpqaykmbsjorwzpyluy` is configured. Its schema and seed have been applied, and the ignored `.env.local` plus repository Actions secrets contain the browser-safe project URL and publishable key. Never copy a service-role key into the browser.

1. The configured database was set up from `supabase/schema.sql`, which creates catalog, stock, user cart, profiles, orders, reviews, RLS policies and the atomic `place_order` function; it also seeds 25 perfumes.
2. In another environment, set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` from that project's browser-safe URL and publishable key. The Pages workflow reads repository Actions secrets with those names.
3. Restart the dev server and register a shopper account. Email confirmation may be required by the Supabase Auth settings.
4. If the database was set up before 22 December 2026, run `supabase/updates/2026-12-22-discovery-set-stock.sql` once in the SQL editor so discovery sets reduce sample stock.
5. To grant admin access, register the trusted account, then run the final commented SQL statement in `supabase/schema.sql` for that exact account email. Role selection is disabled when Supabase is configured.

The SQL place_order function validates inventory, price and address, records the selected demo payment method, writes order rows and decrements only the purchased size/sample stock in one transaction. The cart is stored per authenticated user. RLS limits cart and order access to their owner; admins can manage products and review orders.

Checkout is a fake payment demonstration only. It does not collect card details or charge money.

## Configure real AI features (optional)

The scent finder and review summary have Supabase Edge Function source in supabase/functions. The app has local note matching as a fallback. Real AI requires a Supabase project, signed-in user, deployment of both functions and server-side OPENAI_API_KEY plus OPENAI_MODEL secrets. Neither credential was found, so no AI request can run yet. Never put the OpenAI key in a VITE_ variable or browser code.

After configuring the Supabase CLI for your project, the owner can deploy the functions and set secrets:

~~~powershell
supabase functions deploy scent-finder
supabase functions deploy review-summary
supabase secrets set OPENAI_API_KEY=your-key OPENAI_MODEL=your-supported-model
~~~

The Edge Functions call the OpenAI Responses API from the server, verify the signed-in user, and use the database catalogue/reviews as their source data. The configured model must be enabled for the OpenAI account.

## QA notes

The local domain tests cover combined filters, size pricing, cart line grouping, stock caps, removals, subtotal, selected-size stock reduction, sample stock and discovery-set pricing. Test results are recorded in `logs/TEST_RESULTS.md`. Supabase setup and the 25-row seed are verified. Live Auth, RLS, per-user cart/order persistence and transactional stock reduction still need end-to-end user testing. AI output remains unavailable until an OpenAI key and Edge Functions are configured.

### Masai acceptance checklist

| Check | Result |
|---|---|
| Shopper registration/login flow | Partial — Supabase configured; not end-to-end tested |
| Product catalogue with at least 25 perfumes and 6 brands | Pass — 25 demo products, 8 brands |
| Search and family/gender/price filters | Pass — covered by local tests and storefront |
| Product details and size-specific prices | Pass — details and 30/50/100 ml selectors implemented |
| Sign-in required for bag, checkout and order history | Pass — browser-tested against a simulated Supabase; not live-tested |
| Per-user database cart | Partial — schema/client configured; not live-tested |
| Fake-payment checkout | Partial — simulated payment; persistence path configured, not live-tested |
| User order history and private access | Partial — schema/RLS/client configured; not live-tested |
| Admin add/edit products and protected route | Partial — requires trusted account registration and admin promotion; not live-tested |
| Selected-size stock reduction on order | Partial — SQL transaction and local logic present; live order not tested |
| AI scent finder and review summary | Partial — Edge Function source present; requires OpenAI key and deployed functions |

The project has a public GitHub repository and a public GitHub Pages demonstration, both opened successfully without a GitHub login. The Pages deployment must be rerun after adding Supabase build variables. Checkout is simulated and cloud account/order flows remain unverified. Logs contain a Codex QA report and a genuine Claude Code export for repair step 2; the step 1 export is missing.

The assignment asks for README.md, PLAN.md, a logs/ folder with exported sessions, and a README Pass/Fail test list. `logs/` contains the actual Codex QA report, an availability note, and a genuine Claude Code `/export` for repair step 2 (`logs/02-photos-transcript.md`). The step 1 export is missing and the original Codex build has none; none is fabricated here.

