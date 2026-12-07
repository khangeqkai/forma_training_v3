-- Tightens the rules recorded in 20261207120000_baseline_security.sql.
--
-- 1. profile-pictures bucket: any signed-in user could upload over, update or
--    delete anyone's picture, and anyone could list the bucket (which exposes
--    every user id). Now each user can only touch their own file, the one the
--    app writes: profile_pictures/<user id>_profile. The bucket stays public,
--    so the picture links stored in profiles keep working; it just can't be
--    listed. Uploads are limited to images of at most 10 MB, as in the app.
-- 2. delete_user_account: security definer without a fixed search_path, and
--    callable by signed-out visitors. Now search_path is empty, names are
--    schema-qualified, and only signed-in users can call it.
-- 3. check_username_availability ran as the caller, so row-level security hid
--    every other profile and it always answered "available". It now runs as
--    owner (it returns only a boolean) and only signed-in users can call it.
-- 4. create_default_endurance_profile: security definer, callable by anyone,
--    and it inserts a profile for any user id it is given. Nothing calls it
--    (not the app, not a trigger), so it is dropped.
--
-- The firmware-files bucket is unchanged: public read and list, and no write
-- policy, so only the service role can publish firmware.

-- 1. profile-pictures bucket ------------------------------------------------

drop policy if exists "Public read access" on storage.objects;
drop policy if exists "Allow authenticated upload to profile-pictures 1skn4k9_0" on storage.objects;
drop policy if exists "Authenticated users can upload profile pictures" on storage.objects;
drop policy if exists "Authenticated users can update profile pictures" on storage.objects;
drop policy if exists "Users can delete profile pictures" on storage.objects;

-- Select and update are needed as well as insert: the app uploads with
-- upsert, which overwrites the existing file.
create policy "Users can read own profile picture" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'profile-pictures'
    and name = 'profile_pictures/' || (select auth.uid())::text || '_profile'
  );

create policy "Users can upload own profile picture" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'profile-pictures'
    and name = 'profile_pictures/' || (select auth.uid())::text || '_profile'
  );

create policy "Users can replace own profile picture" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'profile-pictures'
    and name = 'profile_pictures/' || (select auth.uid())::text || '_profile'
  )
  with check (
    bucket_id = 'profile-pictures'
    and name = 'profile_pictures/' || (select auth.uid())::text || '_profile'
  );

create policy "Users can delete own profile picture" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'profile-pictures'
    and name = 'profile_pictures/' || (select auth.uid())::text || '_profile'
  );

update storage.buckets
set file_size_limit = 10485760,
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/gif', 'image/webp']
where id = 'profile-pictures';

-- 2. delete_user_account ----------------------------------------------------

create or replace function public.delete_user_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_user_id uuid := auth.uid();
begin
  if current_user_id is null then
    raise exception 'User must be authenticated to delete account';
  end if;

  -- Every user table references auth.users with on delete cascade
  -- (endurance_breakdown is cleared by the trigger on endurance_sessions),
  -- so deleting the auth user removes all of their rows.
  delete from auth.users where id = current_user_id;
end;
$$;

revoke execute on function public.delete_user_account() from public, anon;
grant execute on function public.delete_user_account() to authenticated;

-- 3. check_username_availability ---------------------------------------------

create or replace function public.check_username_availability(input_username text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  return not exists (
    select 1 from public.user_profiles
    where lower(username) = lower(input_username)
  );
end;
$$;

revoke execute on function public.check_username_availability(text) from public, anon;
grant execute on function public.check_username_availability(text) to authenticated;

-- 4. create_default_endurance_profile ----------------------------------------

drop function if exists public.create_default_endurance_profile(uuid);
