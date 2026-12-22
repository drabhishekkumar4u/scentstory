# ScentStory

An online perfume store built for Masai LEAP AI Residency, Evaluation 1.

## Live URL

**https://drabhishekkumar4u.github.io/scentstory/**

It is public and opens in a private or incognito window without a password. Source code: https://github.com/drabhishekkumar4u/scentstory

Checkout uses a **fake payment**: no card details are collected and no money is charged.

## Tech stack

- React 18 and Vite 6, in plain JavaScript, with Lucide icons
- Supabase JS client
- GitHub Pages hosting, deployed by GitHub Actions (`.github/workflows/pages.yml` runs the tests and build first)
- Supabase Edge Functions (Deno) for the AI features
- AI model: Google Gemini `gemini-3.8-flash` on the free tier, through Gemini's OpenAI-compatible endpoint

## Database used

**Supabase** (Postgres):

- Supabase Auth for sign-up and log-in.
- Row-level security, so each shopper sees only their own cart and orders, and only admins can change products.
- An SQL function, `place_order`, that checks stock and price and lowers stock in one step.

Tables: `products`, `profiles`, `cart_items`, `orders`, `order_items`, `reviews`. The full schema and seed data are in `supabase/schema.sql`; later changes are in `supabase/updates/`.

## What is in it

**The 8 core features:**

1. Sign up and log in
2. Product list from the database
3. Search and filters
4. Product page
5. Cart saved per user
6. Checkout with a fake payment
7. Order history
8. Admin page to add and edit perfumes

**ScentStory rules:**

- 25 perfumes from 9 brands.
- Each perfume has top, heart and base notes and a family (Floral, Woody, Fresh or Spicy).
- 30, 50 and 100 ml sizes, each with its own price and stock, plus 2 ml samples.
- Filters for family, gender and price.

## What I added beyond the minimum

- **Roles and private pages:** you must sign in to use the bag, checkout and orders, and the admin page is for admins only.
- **Use my location:** fills in the city and PIN code at checkout.
- **Discovery set:** any 3 samples for ₹299.
- **Gift wrap:** ₹49, with a message of up to 150 characters.
- **Reviews** with star ratings.
- **AI scent finder:** describe the smells you like and the occasion. The AI (Gemini) suggests 3 ScentStory perfumes and lists the notes that match.
  - The function rejects any perfume or note that is not in the catalogue.
  - If the AI is unavailable, or you are signed out, the store matches notes locally and says so.
- **AI review summary:** once a perfume has 3 or more reviews, a "Customers say" box shows 2–3 sentences and 3–4 tags.
  - It is labelled "AI-generated from customer reviews".
  - It refreshes when a review is added.
- A different photo for each of the 25 perfumes.

## Test list

These checks were run on 22 December 2026. "Live" means the public site, opened in a fresh browser profile with no sign-in.

| # | What I checked | Result | How |
|---:|---|---|---|
| 1 | The store loads 25 perfumes from 9 brands from the database, signed out | **Pass** | Live |
| 2 | Family = Woody plus Gender = Men shows only the 3 woody men's perfumes | **Pass** | Live; the same 3 the database holds |
| 3 | Changing the size changes the price (30 ml ₹499, 50 ml ₹899, 100 ml ₹1,399 on the first perfume) | **Pass** | Live, plus domain tests |
| 4 | The product page shows top, heart and base notes | **Pass** | Live |
| 5 | Wrong use: searching for nonsense ("zzqqxx") shows "No notes found just yet." instead of breaking | **Pass** | Live |
| 6 | Wrong use: pressing "Add to bag" while signed out opens sign-in, and the bag stays empty | **Pass** | Live |
| 7 | Wrong use: signing in with a wrong password shows "Invalid login credentials" and does not sign in | **Pass** | Live |
| 8 | Placing an order lowers stock for the chosen size only, and a discovery set lowers sample stock | **Pass** (local copy) | Domain tests, plus `place_order` run on a local PostgreSQL copy of the schema. Not yet run on the live site, because it would create a real order. |
| 9 | AI functions: they suggest 3 real catalogue perfumes with matching notes, reject an invented perfume, refuse signed-out visitors, and refuse a summary for fewer than 3 reviews | **Pass** (local) | `npm run test:functions` against a stand-in Gemini |
| 10 | The AI features answer on the live site | **Fail** (not live yet) | The functions are not deployed and the Gemini key is not set yet, so the live site shows the local note-match fallback. See "Turn on the AI" below. |

`npm test`: 11 passed, 0 failed. `npm run test:functions`: 4 tests (8 steps) passed. `npm run build`: passed.

Not yet tested on the live site, because these would create real accounts and data: sign-up, the saved cart, a real order, order history, and an admin adding a perfume. Older notes are in [logs/TEST_RESULTS.md](logs/TEST_RESULTS.md).

## Run it on your computer

You need Node.js 20 or newer.

```sh
npm ci
npm run dev
```

To connect your own Supabase project, copy `.env.example` to `.env.local` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. Use only the browser-safe publishable key. Without these values, the app runs in browser-only demo mode.

```sh
npm test
npm run test:functions
npm run build
```

## Turn on the AI (owner steps)

1. In Google AI Studio, create an API key.
2. In the Supabase dashboard, open **Edge Functions → Secrets**. Add a secret named **`GEMINI_API_KEY`** whose value is the key.
3. Deploy the two functions with JWT verification turned off. The store uses a publishable key, which the built-in check does not accept; each function checks access itself.

   ```sh
   npx supabase login
   npx supabase link --project-ref <your project reference>
   npx supabase functions deploy scent-finder --no-verify-jwt
   npx supabase functions deploy review-summary --no-verify-jwt
   ```

4. Optional: to use a different Gemini model, add a `GEMINI_MODEL` secret.

The key never goes in the code, in GitHub or in the browser.

On the free tier, Google may use the text sent to Gemini to improve its products. That text is the scent descriptions and review text; reviewer names and emails are not attached.

## Other files

- [CLAUDE.md](CLAUDE.md): the rules and context given to Claude Code.
- [PLAN.md](PLAN.md): the build plan.
- [SUBMISSION.md](SUBMISSION.md): submission notes and what is unfinished.
- [logs/](logs/): session logs.
  - The repair step 2 session (perfume photos) is a genuine Claude Code `/export`: [logs/02-photos-transcript.md](logs/02-photos-transcript.md).
  - The original build was done in Codex, which has no Claude export.
  - The step 1 export is missing.
  - See [logs/SESSION_AVAILABILITY.md](logs/SESSION_AVAILABILITY.md).
