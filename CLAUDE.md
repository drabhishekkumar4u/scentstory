# Project guidance

This file gives coding assistants project context. It is not a Claude Code session transcript or an exported session log.

## Project overview

ScentStory is a React 18 storefront built with Vite 6. The current public GitHub Pages site is a browser-local demonstration. Supabase is not configured, so demo account/cart/order/review/catalogue data stays in the current browser and is not secure multi-user storage.

## Useful commands

```sh
npm ci
npm run dev
npm test
npm run build
npm run preview
```

The Node test suite covers catalogue filters, size-specific prices and inventory, cart operations, order inventory logic, samples and discovery-set pricing. It does not validate a live Supabase project.

## Main files

- `src/App.jsx`: storefront, account, cart, checkout, orders and admin UI.
- `src/domain.js`: catalogue filtering, cart totals and inventory domain helpers.
- `src/data.js`: demo catalogue data.
- `supabase/schema.sql`: planned database schema, row-level policies and order function.
- `supabase/functions/`: optional AI scent finder and review-summary functions.
- `test/domain.test.js`: local domain tests.
- `.github/workflows/pages.yml`: test, build and GitHub Pages deployment workflow.

## Safety and verification

- Do not add secrets, `.env.local`, personal data, build output or dependencies to Git.
- Only browser-safe Supabase URL and anon/publishable key belong in `VITE_` variables. Never expose a service-role or OpenAI key to the browser.
- Keep the demo-only and Supabase-not-configured disclosures accurate until a backend is configured and tested.
- After source changes, run `npm test` and `npm run build`; distinguish local checks from live Supabase integration tests.
- Do not fabricate Claude Code session logs. Genuine `/export` files belong under `logs/` only when available.
