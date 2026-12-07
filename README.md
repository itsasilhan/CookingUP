# CookingUP

English meal-decision MVP for Team 11. The frontend follows the supplied Figma screenshots. It includes landing, real Supabase email/password auth integration, a private reusable profile, context intake, server-filtered shortlist, recipe details, `Cook this` measurement and an owner-only aggregate dashboard.

## Run locally

Serve this directory using any static HTTP server, for example `python -m http.server 4173`. Node 22: `node --test tests/*.test.js`, then `node build.mjs`.

Without backend configuration the site clearly offers sample browsing only. It does not create pretend accounts or fabricate analytics. Sample recipes are not verified allergy recommendations.

## Connect Supabase

1. Create a free project and apply all SQL files in `supabase/migrations/` in numerical order using the SQL editor or migrations tool.
2. Set the project URL and **publishable/anon client key** in `config.js`. Never use a secret/service-role key in browser code or GitHub.
3. In Auth URL Configuration, set Site URL to the final deployed site and allow the local preview URL as appropriate. Keep email confirmation enabled. For use beyond a small pilot, configure your own SMTP sender; the default sender has restrictions.
4. Create and confirm your own account. Insert its UUID into `public.app_admins` from the administrative SQL editor. No public API can grant this role. The dashboard is `#/analytics`.
5. Review seed recipes with two human reviewers, reconcile *all* ingredients (including optional toppings) against tags and time, and publish only reviewed records. `supabase/sample-seed.sql` intentionally keeps every record unverified. Never flip verification merely to make results appear.
6. Test with two accounts: a profile must be inaccessible to the other account; non-admin analytics access must fail. Test confirmation, reset email, sign-in and refresh on the actual domain.

Profile data is owner-only through RLS. Shortlists and decisions are computed through authenticated database functions using server timestamps. Raw analytics tables are not exposed to users. Empty sessions remain in storage. A choice can be recorded once and only for a recipe returned in that session. The server rechecks current allergy restrictions at choice time.

## Publish through GitHub Pages

Push to `itsasilhan/CookingUP`, branch `main`. In repository Settings → Pages choose GitHub Actions. `.github/workflows/pages.yml` tests and uploads the static build. Relative asset paths and hash routes support the `/CookingUP/` project path.

## Analytics

The private owner dashboard shows profile count, intake/shortlist/choice counts, median decision seconds, shortlist success, short-result count, recipe reports, and 7-day return for cohorts with a full 7-day observation window. No sample traffic is logged. It does not claim a safety audit from report counts, and does not display raw allergy profiles. Unique landing visitors are **not yet collected**. Setup duration measures time on the form and is approximate; server session timestamps govern K1.

## Launch status / checks still required

Until an authorized Supabase project is connected, backend SQL and browser auth integration cannot be verified end to end. Verify migration execution and RLS on the real project before opening registration to participants. Check SMTP delivery. Content needs human verification. Real API timing and KPIs need real usage. Do not represent the sample preview as a completed production service.

Food photographs are illustrative Unsplash assets; pictured garnishes may differ from recipe ingredient lists. The app makes no medical safety guarantee. No advertising trackers are included.

Cooking guide: each sample recipe includes structured step title, image, instruction and per-step ingredients. The sidebar, previous/next controls and mobile layout are keyboard accessible. Pasta preparation/boiling/sauce images are generated illustrations; other recipe stage images are serving suggestions, not verified step photography.

## Original repository note

# CookingUP