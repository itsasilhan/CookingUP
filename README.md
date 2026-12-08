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

## Deployment status (8 December 2026)

Live site: https://itsasilhan.github.io/CookingUP/. GitHub Actions builds and publishes the `main` branch. The production Supabase project is connected; the browser contains only its public client key. The Site URL points to the GitHub Pages address.

All three migrations and all ten recipes have been applied. RLS is enabled on all five application tables. The transactional SQL checks in `tests/backend.sql` passed on the deployed database: profile isolation, non-owner analytics denial, allergy/dislike/time filtering, optional peanut exclusion, latest-profile revalidation and idempotent recipe decisions. Test fixtures were rolled back. Anonymous direct recipe and analytics requests are denied.

The owner's email confirmation and signed-in analytics page were verified in the live browser. Owner access was assigned to the confirmed account through administrative SQL; public clients cannot assign administrators. Counts currently reflect actual activity, with no fabricated visits or outcomes.

Custom Gmail SMTP is enabled. After correcting the SMTP username and configuring a Google app password, the owner confirmed successful delivery and account confirmation for a second email address outside the Supabase team. SMTP credentials remain in Supabase and are not included in this repository.

The password-recovery callback is registered before authentication initialization, so a recovery redirect opens the new-password form. An isolated browser test reproduced the previous landing-page redirect and verified the fix on the published site using a synthetic session with intercepted backend requests. Actual password-reset email delivery and password submission still require an end-to-end check. Never publish SMTP credentials, account passwords or secret/service-role keys.

The owner confirmed approval of all ten recipes by Alikhan and Arys on 8 December 2026. Migration 003 published that collection; personalized search now returns matching recipes. `tests/published-catalog.sql` passed against production: a 30-minute search with tomato, pasta and basil returns five recipes with tomato basil pasta first; an updated wheat exclusion blocks a previously offered pasta recipe; quick vegan results respect wheat, time and diet filters. QA events were rolled back. Recipe sign-off is documented in `supabase/RECIPE_REVIEW.md`. Bundled sample data remains unpublished by default for fresh installations, which require their own review. Measured KPIs need real participant usage; landing visitor analytics are not collected.

Food photographs are illustrative Unsplash assets; pictured garnishes may differ from recipe ingredient lists. The app makes no medical safety guarantee. No advertising trackers are included.

Cooking guide: each sample recipe includes structured step title, image, instruction and per-step ingredients. The sidebar, previous/next controls and mobile layout are keyboard accessible. Pasta preparation/boiling/sauce images are generated illustrations; other recipe stage images are serving suggestions, not verified step photography.

## Original repository note

# CookingUP
