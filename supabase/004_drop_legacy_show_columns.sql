-- Run only after the v2 frontend is live on GitHub Pages.
alter table public.shows
  drop column if exists ticketing,
  drop column if exists memo,
  drop column if exists cast_list;
