-- Split the old Concert category into:
--   Concert   = 演唱會 (pop / live concert)
--   Classical = 音樂會 (orchestral / instrumental concert)
-- Existing rows whose title contains 音樂會 move to Classical.
-- 《進擊的巨人》 orchestral tour is inserted directly as Classical.

alter table public.shows drop constraint if exists shows_category_check;
alter table public.shows
  add constraint shows_category_check
  check (category in ('Play', 'Musical', 'Concert', 'Classical'));

update public.shows
set category = 'Classical', theme_color = '#3A4A5A'
where category = 'Concert'
  and title like '%音樂會%';
