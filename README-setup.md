# Stagelog website setup

- GitHub repository: https://github.com/lee3334/stagelog (public)
- Supabase project: Stagelog
- Supabase project ref: zmiuermgyjqzyuplszmo
- Supabase URL: https://zmiuermgyjqzyuplszmo.supabase.co
- Region: ap-northeast-1
- Access model chosen 2026-12-13: public read, signed-in owner can edit
- Hosting: GitHub Pages from main branch root, https://lee3334.github.io/stagelog/
- Frontend: single-file `index.html`

## Database

- `supabase/001_shows_recommended.sql` — initial `shows` table, RLS, public `posters` bucket
- `supabase/002_owner_email_lock.sql` — write policies restricted to the confirmed owner email (placeholder in repo)
- `supabase/003_shows_v2.sql` — adds `subtitle`, `status` (`watched`/`upcoming`), `platform`, `notes`, `cast_members` (`[{"role","name"}]`), English categories (`Play`/`Musical`/`Concert`), and a GIN index on `cast_members` for artist-history lookups
- `supabase/004_drop_legacy_show_columns.sql` — drops legacy `ticketing`/`memo`/`cast_list` after the v2 frontend is live
- Extra columns kept: `user_id` (RLS ownership), `theme_color` (ticket/poster theming), `created_at`, `updated_at`

On 2026-12-13 the 9 erroneous test records were deleted (local backup kept outside the repo) and replaced with Lee's corrected 18 records for 2026 (Play 1, Musical 6, Concert 11; watched 17, upcoming 1). The old in-page 9-show seed was removed from the frontend.

## Auth

- Auth Site URL: https://lee3334.github.io/stagelog/
- Redirect URL: https://lee3334.github.io/stagelog/**
- Owner account is registered and email-confirmed. The owner email is intentionally not stored in this repository.
- Consider disabling public sign-ups in Supabase Auth settings.

## Remaining checks

1. Test owner create/edit/delete and poster upload under `<user-id>/<filename>` on the live site.
2. Revoke the unused replacement Supabase access token if it was created.
