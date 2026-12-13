-- Recommended version: anyone can read shows/posters,
-- only the signed-in owner can create, update, or delete their own records.
-- Poster uploads must use a path starting with the owner's user id:
--   <auth.uid()>/<filename>

create table if not exists public.shows (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null check (btrim(title) <> ''),
  category text not null default '音樂劇',
  show_date date not null,
  show_time text not null default '',
  venue text not null default '',
  seat text not null default '',
  price numeric not null default 0 check (price >= 0),
  currency text not null default 'TWD' check (char_length(currency) = 3),
  ticketing text not null default '',
  ticket_url text not null default '',
  poster_url text not null default '',
  theme_color text not null default '#2C2621'
    check (theme_color ~ '^#[0-9A-Fa-f]{6}$'),
  memo text not null default '',
  cast_list jsonb not null default '[]'::jsonb
    check (jsonb_typeof(cast_list) = 'array'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists shows_show_date_idx
  on public.shows (show_date desc);
create index if not exists shows_user_id_idx
  on public.shows (user_id);

create or replace function public.set_shows_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists shows_set_updated_at on public.shows;
create trigger shows_set_updated_at
before update on public.shows
for each row execute function public.set_shows_updated_at();

alter table public.shows enable row level security;

-- Data API privileges. RLS policies below still decide which rows each role can access.
grant select on public.shows to anon;
grant select, insert, update, delete on public.shows to authenticated;

drop policy if exists "Public access shows" on public.shows;
drop policy if exists "Public read shows" on public.shows;
drop policy if exists "Owner insert shows" on public.shows;
drop policy if exists "Owner update shows" on public.shows;
drop policy if exists "Owner delete shows" on public.shows;

create policy "Public read shows"
on public.shows for select
using (true);

create policy "Owner insert shows"
on public.shows for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Owner update shows"
on public.shows for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Owner delete shows"
on public.shows for delete
to authenticated
using (auth.uid() = user_id);

insert into storage.buckets (id, name, public)
values ('posters', 'posters', true)
on conflict (id) do update set public = true;

drop policy if exists "Public read posters" on storage.objects;
drop policy if exists "Public upload posters" on storage.objects;
drop policy if exists "Public update posters" on storage.objects;
drop policy if exists "Public delete posters" on storage.objects;
drop policy if exists "Owner upload posters" on storage.objects;
drop policy if exists "Owner update posters" on storage.objects;
drop policy if exists "Owner delete posters" on storage.objects;

create policy "Public read posters"
on storage.objects for select
using (bucket_id = 'posters');

create policy "Owner upload posters"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Owner update posters"
on storage.objects for update
to authenticated
using (
  bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Owner delete posters"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);
