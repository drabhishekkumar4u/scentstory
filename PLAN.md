# ScentStory implementation plan

## Masai minimum — local implementation

- [x] Shopper registration/login flow; use Supabase Auth when configured and a clearly labelled browser-only demo otherwise.
- [x] Catalogue with 25 sample perfumes from 8 brands, image, family, gender, and top/heart/base notes.
- [x] Search plus family, gender, and price filters.
- [x] Product detail view with size selection and size-specific price/stock.
- [x] Cart line separation by product/size, stock cap, and per-user Supabase cart table.
- [x] Address checkout with simulated payment choices only; no card data or real charge.
- [x] Per-user Supabase order history and browser-only demo history.
- [x] Admin add/edit interface and protected /admin route; RLS protects product mutations.
- [x] Atomic order SQL validates inventory and decrements only the purchased size.

## Masai acceptance proofs

- [x] Woody + Men filters are available together.
- [x] Selecting a bottle size updates its displayed price.
- [x] SQL transaction checks and decrements that selected size (unit-tested domain stock logic; live DB test still blocked).
- [x] A saved admin product is prepended to the storefront (database write path ready; live verification blocked).

## Bonus features

- [x] 2 ml perfume samples and three-sample discovery set for ₹299.
- [x] Gift wrap for ₹49 and message up to 150 characters saved on order.
- [x] Browser location lookup fills city and PIN code when permission is granted.
- [x] Reviews, 1–5 ratings, average rating and review count.
- [x] OpenAI-backed scent finder and review summary source code, behind authenticated Supabase Edge Functions.
- [ ] Configure Supabase project URL and anon key, run schema.sql, create shopper/admin accounts, verify RLS and order flows.
- [ ] Configure OPENAI_API_KEY and OPENAI_MODEL as Supabase function secrets, deploy functions, verify genuine AI output.
  - Update 22 Dec 2026: the AI provider changed to Google Gemini's free tier (owner's choice). Both functions were rewritten for Gemini and tested locally; the owner still needs to add the GEMINI_API_KEY secret and deploy them.
- [ ] Obtain approval before deployment/publication; then add the live URL and public repository URL to this README.

## Required handoff material

- [x] README.md: stack, database, setup commands, extra features, and test checklist link.
- [x] PLAN.md.
- [x] logs/TEST_RESULTS.md with local test results.
- [ ] Claude Code /export session files: step 2 (photos) is exported in logs/02-photos-transcript.md; the step 1 export is missing; the original build was done in Codex, so it has no Claude export. See logs/SESSION_AVAILABILITY.md.
- [ ] Live URL/public GitHub repository: deployment and publication need owner approval.

