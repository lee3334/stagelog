# Stagelog website setup

- GitHub account: lee3334 (connected; repository not chosen yet)
- Supabase project: Stagelog
- Supabase project ref: zmiuermgyjqzyuplszmo
- Supabase URL: https://zmiuermgyjqzyuplszmo.supabase.co
- Region: ap-northeast-1
- Access model chosen 2026-12-13: public read, signed-in owner can edit
- SQL applied 2026-12-13: supabase/001_shows_recommended.sql
- Verified: shows table exists with RLS enabled, public SELECT works through the Data API, anonymous INSERT is rejected, posters bucket is public with owner-only write policies
- Auth state at setup: 0 users, email sign-up enabled, site URL still http://localhost:3000
- Hosting: not chosen yet (Vercel recommended)
- Frontend code: waiting for user to provide

## Owner restriction

Applied 2026-12-13 from supabase/002_owner_email_lock.sql. Write policies for shows and posters require Lee's confirmed owner email and matching user id. The rendered email is intentionally not stored in this repository-ready file.

## Next steps
1. Lee registers with the owner email and confirms it. Consider disabling public sign-ups afterward.
2. Create or select the GitHub repository and add frontend code.
3. Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY in the hosting provider. Never expose secret or service-role keys in frontend code.
4. Deploy, then configure Supabase Auth site URL and redirect URLs for the production domain.
5. Test public browsing, owner login, create/edit/delete, and poster upload under `<user-id>/<filename>`.
