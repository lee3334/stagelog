-- Restrict all writes to one confirmed owner email.
-- Replace __OWNER_EMAIL__ with Lee's login email before applying.
-- Public read policies from 001_shows_recommended.sql remain unchanged.

create or replace function public.is_stagelog_owner()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users
    where id = auth.uid()
      and lower(email) = lower('__OWNER_EMAIL__')
      and email_confirmed_at is not null
  );
$$;

revoke all on function public.is_stagelog_owner() from public;
grant execute on function public.is_stagelog_owner() to authenticated;

drop policy if exists "Owner insert shows" on public.shows;
drop policy if exists "Owner update shows" on public.shows;
drop policy if exists "Owner delete shows" on public.shows;

create policy "Owner insert shows"
on public.shows for insert
to authenticated
with check (public.is_stagelog_owner() and auth.uid() = user_id);

create policy "Owner update shows"
on public.shows for update
to authenticated
using (public.is_stagelog_owner() and auth.uid() = user_id)
with check (public.is_stagelog_owner() and auth.uid() = user_id);

create policy "Owner delete shows"
on public.shows for delete
to authenticated
using (public.is_stagelog_owner() and auth.uid() = user_id);

drop policy if exists "Owner upload posters" on storage.objects;
drop policy if exists "Owner update posters" on storage.objects;
drop policy if exists "Owner delete posters" on storage.objects;

create policy "Owner upload posters"
on storage.objects for insert
to authenticated
with check (
  public.is_stagelog_owner()
  and bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Owner update posters"
on storage.objects for update
to authenticated
using (
  public.is_stagelog_owner()
  and bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  public.is_stagelog_owner()
  and bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Owner delete posters"
on storage.objects for delete
to authenticated
using (
  public.is_stagelog_owner()
  and bucket_id = 'posters'
  and (storage.foldername(name))[1] = auth.uid()::text
);
