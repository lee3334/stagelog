-- StageLog shows schema v2 (2026-12-13)
-- Adds subtitle/status/platform/notes/cast_members and English categories.
-- Legacy ticketing/memo/cast_list columns are kept during the frontend
-- transition and dropped by 004_drop_legacy_show_columns.sql afterwards.
-- user_id/theme_color/timestamps remain for RLS, poster theming, and auditing.

alter table public.shows
  add column if not exists subtitle text,
  add column if not exists status text not null default 'upcoming',
  add column if not exists platform text,
  add column if not exists notes text,
  add column if not exists cast_members jsonb not null default '[]'::jsonb;

alter table public.shows
  alter column category set default 'Musical',
  alter column ticket_url drop not null,
  alter column ticket_url set default null,
  alter column poster_url drop not null,
  alter column poster_url set default null;

alter table public.shows drop constraint if exists shows_category_check;
alter table public.shows
  add constraint shows_category_check
  check (category in ('Play', 'Musical', 'Concert'));

alter table public.shows drop constraint if exists shows_status_check;
alter table public.shows
  add constraint shows_status_check
  check (status in ('watched', 'upcoming'));

alter table public.shows drop constraint if exists shows_cast_members_check;
alter table public.shows
  add constraint shows_cast_members_check
  check (jsonb_typeof(cast_members) = 'array');

create index if not exists shows_category_status_date_idx
  on public.shows (category, status, show_date desc);
create index if not exists shows_cast_members_gin_idx
  on public.shows using gin (cast_members);
