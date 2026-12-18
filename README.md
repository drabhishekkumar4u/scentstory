# ScentStory

Masai Evaluation 1 perfume store. The assignment brief is linked in [the original ScentStory email](https://docs.google.com/document/d/1nENwbQTfRv12RjA4b8ye3IHX4I0aOMgUxijSQyqhlEw/view).

> **DEMO ONLY — Supabase is not configured.** The current app uses browser-local demo data for account state, cart, orders, reviews and catalogue edits. Data is not shared across users or devices. Authentication and admin role selection are not secure in demo mode. There is no live multi-user backend.

## Submission details

- **Public demonstration:** https://drabhishekkumar4u.github.io/scentstory/ (GitHub Pages deployment succeeded; opened while signed out on 18 December 2026.)
- **Public source:** https://github.com/drabhishekkumar4u/scentstory
- **Limitations:** Browser-local demonstration only. Supabase is not configured; data is not shared across users/devices, demo login/admin are not secure, and there is no live multi-user backend. AI features need Supabase/OpenAI credentials.
- **Stack:** React 18, Vite 6, JavaScript, Lucide React, Supabase JS.
- **Database:** Supabase Postgres, Auth, Row Level Security and SQL functions. Local demo mode uses browser storage.
- **Beyond the minimum:** individual 2 ml samples, 3-sample discovery set, gift wrap/message, location-assisted city/PIN, review ratings, optional AI scent recommendations and AI review summaries.
- **Test checklist:** see [logs/TEST_RESULTS.md](logs/TEST_RESULTS.md). The unit suite is runnable locally; Supabase and AI checks need credentials.
- **Deployment/submission handoff:** see [SUBMISSION.md](SUBMISSION.md) for exact gated steps and current blockers.
- **Local walkthrough:** see [DEMO_GUIDE.md](DEMO_GUIDE.md).
- **Security review:** see [logs/SECURITY_REVIEW.md](logs/SECURITY_REVIEW.md); no live credentials were found.
- **Claude session exports:** see [logs/SESSION_AVAILABILITY.md](logs/SESSION_AVAILABILITY.md); no matching export was found locally.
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

## Demo mode

Without Supabase configuration the app runs with 25 sample perfumes. Accounts, cart, orders and reviews stay in this browser only. Select Admin preview at sign-in to view local catalog management. Demo accounts are not secure and must not be exposed as a production multi-user store. Follow [DEMO_GUIDE.md](DEMO_GUIDE.md) for the local walkthrough.

## Configure Supabase

No Supabase URL or key was found in the workspace or environment when this project was inspected. Do not copy any service-role key into the browser.

1. Create a Supabase project and run supabase/schema.sql in the SQL Editor. This creates the catalogue, size/sample stock, user cart, profiles, orders, review tables, RLS policies and atomic place_order function. It also seeds 25 perfumes.
2. Copy .env.example to .env.local and set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY using the project's browser-safe anon/publishable values.
3. Restart the dev server, then create a shopper account.
4. To grant admin access, use the final commented SQL statement in supabase/schema.sql for the exact account email. The admin role is read from profiles; role selection is disabled when Supabase is configured.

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

The 10 local domain tests cover combined filters, size pricing, cart line grouping, stock caps, removals, subtotal, selected-size stock reduction, sample stock and discovery-set pricing. Test results are recorded in logs/TEST_RESULTS.md. Live Supabase authentication, RLS, persistent cart, fake checkout and AI output remain blocked until credentials are provided; no project data was created in an external service during this work.

### Masai acceptance checklist

| Check | Result |
|---|---|
| Shopper registration/login flow | Partial — demo works locally; real Supabase Auth needs credentials |
| Product catalogue with at least 25 perfumes and 6 brands | Pass — 25 demo products, 8 brands |
| Search and family/gender/price filters | Pass — covered by local tests and storefront |
| Product details and size-specific prices | Pass — details and 30/50/100 ml selectors implemented |
| Per-user database cart | Partial — Supabase path coded, not live-tested |
| Fake-payment checkout | Partial — demo choices implemented; persistent order flow needs Supabase |
| User order history and private access | Partial — schema/RLS/client paths present, not live-tested |
| Admin add/edit products and protected route | Partial — code/schema present, requires configured admin and live verification |
| Selected-size stock reduction on order | Partial — transaction and domain logic present; only local logic tested |
| AI scent finder and review summary | Partial — Edge Function source present; API credentials/configuration missing |

The project has a public GitHub repository and public GitHub Pages demonstration. Both opened successfully without a GitHub login. The demonstration is explicitly labelled and must not be described as a production multi-user store. Logs contain a Codex QA report; no Claude Code session export is available.

The assignment asks for README.md, PLAN.md, a logs/ folder with exported sessions, and a README Pass/Fail test list. `logs/` contains the actual Codex QA report and an availability note; no Claude Code `/export` session file was available, and none is fabricated here.
