# ScentStory test results

Last run: 2026-12-18 (local Windows environment).

## Pass/fail checklist

| # | Acceptance check | Result | Evidence |
|---:|---|---|---|
| 1 | Woody + Men filters can be applied together | PASS | Filter helper unit test |
| 2 | Search matches fragrance notes | PASS | Filter helper unit test |
| 3 | Selected bottle size determines its price and stock | PASS | Domain unit test; storefront shows separate 30/50/100 ml choices |
| 4 | Cart groups the same product/size, caps stock, and removes zero quantity | PASS | Domain unit tests |
| 5 | Different sizes remain separate cart rows | PASS | Domain unit test |
| 6 | Discovery set and gift wrap are included in totals | PASS | Domain unit test |
| 7 | Order reduces only purchased bottle size; sample decrements sample inventory | PASS | Domain unit tests; live SQL not exercised |
| 8 | Catalogue opens locally with 25 perfumes and required filters | PASS | Browser smoke check at `http://127.0.0.1:5173/` |
| 9 | Production build completes | PASS | `npm run build` |
| 10 | Supabase auth, per-user cart/order/RLS, admin workflow and database stock update | FAIL — blocked | No Supabase project URL/key; database setup and live integration test were not possible |

`npm test`: 10 passed, 0 failed. This test suite validates local domain logic. It does not prove live Supabase behavior.

`npm run build`: passed with Vite 6.4.6.

AI scent recommendations and review summaries have authenticated Supabase Edge Function source, but no `OPENAI_API_KEY`, model, or Supabase project is configured. Real AI output remains unverified and unavailable until configured.

The app was started locally and the storefront rendered with all 25 catalog cards, filters, size options and discovery set visible. GitHub Actions run 50354600624 (attempt 2) passed hosted tests and build and deployed GitHub Pages. The public demo and repository were opened while signed out; the live page displayed all 25 products and the demo-only disclosure. Supabase-dependent features remain unverified.


## Update: 2026-12-22

Sign-in gate, sign-out privacy and discovery-set stock. None of this was run against the live Supabase project.

| Check | Result | Evidence |
|---|---|---|
| Domain tests and production build | PASS | `npm test`: 11 passed, 0 failed; `npm run build` |
| Signed-out visitor opening the bag, adding to the bag, building a discovery set or opening orders gets the sign-in panel | PASS | Chromium, simulated Supabase and browser-only demo |
| After sign-out, no order or address stays in the browser, and the next shopper's checkout is blank | PASS | Chromium, simulated Supabase |
| `place_order` takes one 2 ml sample per discovery-set perfume and refuses when stock is short | PASS | Local PostgreSQL 16: original schema, then the update file |
| The same flows on the live Supabase project | NOT RUN | Needs the SQL update and real accounts |
