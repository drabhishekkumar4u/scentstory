# ScentStory local demonstration

## What this demonstrates

Supabase is configured and seeded with 25 perfumes. When the project URL and publishable key are present, account, cart, order, review, and product data use Supabase; without them, the app falls back to browser-local demo storage. Live Auth and order flows still need end-to-end testing. Checkout only records a simulated order and takes no payment.

## Start it

In PowerShell, open the project directory and run:

```powershell
npm ci
npm run dev
```

Open the `Local` URL printed by Vite, usually `http://localhost:5173/`. Keep the terminal running while presenting.

In the configured project environment, `.env.local` is already set and ignored by Git. On another machine, set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env.local` from the Supabase project settings before starting Vite. Without these values, the app uses browser-local mode.

## Walkthrough

1. Browse the 25-perfume catalogue; combine family, gender, search and price filters.
2. Open a perfume, choose 30, 50 or 100 ml, and confirm the displayed price changes with the selected size.
3. Add a size to the bag. Show quantity controls and the subtotal.
4. Try the 2 ml sample and the three-sample discovery set.
5. Continue to checkout, enter a demo address, select either demo payment option, and confirm. No payment is taken.
6. Open My orders to see the browser-local demo order.
7. Admin catalogue editing requires a registered account promoted to `admin` in `public.profiles`; the browser-local Admin preview selector appears only when Supabase is not configured.

## Reset demo data

In browser developer tools, open Application (Chrome/Edge) → Local Storage → `http://localhost:5173`, delete keys beginning `ss-`, and refresh. This resets the local demo catalogue, cart, orders, reviews, and demo user state.

## Build and tests

```powershell
npm test
npm run build
```

The local tests cover domain logic only. They do not validate multi-user access, public hosting, or live inventory updates. The database schema and seed were applied; use two separate accounts to verify Auth, RLS, order persistence and selected-size stock reduction before describing those flows as verified.

