# ScentStory local demonstration

## What this demonstrates

This is a **browser-local demonstration**. Supabase is not configured. The catalogue starts with 25 sample perfumes. Account state, cart, orders, reviews, and local admin product changes are saved in the current browser's local storage; they are not shared with another browser or user. Do not use real passwords, claim that accounts are secure, or describe this as a live multi-user store. Checkout only records a fake demo order and takes no payment.

## Start it

In PowerShell, open the project directory and run:

```powershell
npm ci
npm run dev
```

Open the `Local` URL printed by Vite, usually `http://localhost:5173/`. Keep the terminal running while presenting.

## Walkthrough

1. Browse the 25-perfume catalogue; combine family, gender, search and price filters.
2. Open a perfume, choose 30, 50 or 100 ml, and confirm the displayed price changes with the selected size.
3. Add a size to the bag. Show quantity controls and the subtotal.
4. Try the 2 ml sample and the three-sample discovery set.
5. Continue to checkout, enter a demo address, select either demo payment option, and confirm. No payment is taken.
6. Open My orders to see the browser-local demo order.
7. To show local admin catalogue editing, open My account, choose **Admin preview**, and use non-sensitive test-only form values. This is a demo shortcut, not real authorization.

## Reset demo data

In browser developer tools, open Application (Chrome/Edge) → Local Storage → `http://localhost:5173`, delete keys beginning `ss-`, and refresh. This resets the local demo catalogue, cart, orders, reviews, and demo user state.

## Build and tests

```powershell
npm test
npm run build
```

The local tests cover domain logic only. They do not validate Supabase, multi-user access, public hosting, or live inventory updates.

