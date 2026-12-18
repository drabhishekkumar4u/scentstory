# Security and privacy review

Reviewed 2026-12-18 before any public sharing.

- No `.env.local`, `.env`, service-role key, Supabase URL/key value, OpenAI key, private-key block, or live credential was found in the project or its available environment configuration.
- `.env.example` contains blank Supabase URL and anon-key values. The Supabase anon/publishable key is designed for browser use, but it still must be paired with correctly configured Row Level Security. Never expose a service-role key in the frontend.
- Scans found only expected secret variable names in documentation/Edge Function code and placeholder email strings such as `you@example.com` / `admin@example…`; no personal email address was found in source, tests, SQL or environment example.
- `.gitignore` excludes `.env`, `.env.*` (except `.env.example`), `node_modules`, `dist`, Vercel/Netlify state, `*.log` files, and zip archives. The tracked `logs/` folder contains only the intended review and test documents.
- The local demo intentionally permits a demo admin role and uses browser storage. It is not secure authentication or server-side authorization; do not expose demo mode as a public multi-user store.
- Supabase RLS, database functions and Edge Function authorization have not been exercised against a live project because credentials are unavailable. Review the SQL policies and verify them with separate shopper/admin accounts before production use.
- This scan was completed before public release. No real credentials or private local paths were found. The public source includes `.env.example` with blank values and excludes `.env.local`, build output and dependencies.

