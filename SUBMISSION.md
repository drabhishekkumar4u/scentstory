# Submission notes

Last updated: 22 December 2026.

## Links

- Live URL: https://drabhishekkumar4u.github.io/scentstory/ (public; checked in a fresh, signed-out browser on 22 December 2026)
- Public repo: https://github.com/drabhishekkumar4u/scentstory

The Masai form deadline in the brief was Friday 18 December, 8:00 PM IST, and demo day was 19 December. Check with Masai whether a late or updated submission is accepted.

## Done

- The store, Supabase database, sign-in gate, unique perfume photos, discovery-set stock and the Gemini version of both AI functions are on `main`.
- Checks:
  - `npm test`: 11 of 11 pass.
  - `npm run test:functions`: 4 tests (8 steps) pass.
  - `npm run build`: passes.
- The README has the brief's required sections: live URL, tech stack, database, extras, and a 10-item Pass/Fail test list.
- CLAUDE.md now matches the brief and the current setup.

## Unfinished

1. **AI is not live yet.** The code is ready and tested against a stand-in Gemini, but it needs the owner to:
   1. Create a Gemini API key in Google AI Studio.
   2. Add it in Supabase under **Edge Functions → Secrets** with the name **`GEMINI_API_KEY`**.
   3. Deploy `scent-finder` and `review-summary` with JWT verification off (the commands are in the README under "Turn on the AI").

   Until then, the live site shows the local note-match fallback, and test 10 in the README stays **Fail**.
2. **No real Gemini answer has been seen yet.** After deploying, sign in and try the scent finder once. Add 3 reviews to one perfume and check that the "Customers say" box appears. Then change test 10 in the README to Pass.
3. **Flows not tested on the live site**, because they create real data: sign-up, the saved cart, a real order lowering stock, order history, and an admin adding a perfume. Test them with two accounts before calling them Pass. To make an admin, register the account, then run the last commented SQL line in `supabase/schema.sql` for that email.
4. **Session logs.** The step 2 export is in `logs/02-photos-transcript.md`. The step 1 export is missing, and the original Codex build has none. This session (steps 3 and 4) should be saved with `/export logs/03-ai-and-docs.md`, and any keys blanked out before pushing.
