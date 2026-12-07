-- REFERENCE ONLY. NEVER RUN THIS FILE.
--
-- The security rules live in production on 2026-12-07, before
-- supabase/migrations/20261207120100_tighten_security.sql, recorded from the
-- database (not written by hand). Running it would recreate the insecure
-- storage policies and the unpinned delete_user_account that the migration
-- replaced, and it fails anyway: the tables are not created in this repo.
--
-- Also verified in production on 2026-12-07 (not recorded below as DDL):
-- user_id references auth.users(id) ON DELETE CASCADE in climbing_metrics,
-- endurance_profiles, endurance_sessions, maxpull_sessions,
-- sustainable_sessions, training_breakdown, training_devices,
-- training_profiles, training_session and user_profiles.
-- endurance_breakdown.user_id is text with no foreign key; its rows are
-- removed by trigger trigger_cascade_delete_endurance_breakdown on
-- endurance_sessions. delete_user_account relies on these.

-- Row-level security
alter table public."climbing_metrics" enable row level security;
alter table public."endurance_breakdown" enable row level security;
alter table public."endurance_profiles" enable row level security;
alter table public."endurance_sessions" enable row level security;
alter table public."maxpull_sessions" enable row level security;
alter table public."sustainable_sessions" enable row level security;
alter table public."training_breakdown" enable row level security;
alter table public."training_devices" enable row level security;
alter table public."training_profiles" enable row level security;
alter table public."training_session" enable row level security;
alter table public."user_profiles" enable row level security;

-- Policies
create policy "Users can delete own climbing metrics" on public."climbing_metrics"
  as permissive for delete to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can insert own climbing metrics" on public."climbing_metrics"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update own climbing metrics" on public."climbing_metrics"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view own climbing metrics" on public."climbing_metrics"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can delete own endurance rep breakdowns" on public."endurance_breakdown"
  as permissive for delete to public
  using ((auth.uid())::text = user_id);

create policy "Users can insert own endurance rep breakdowns" on public."endurance_breakdown"
  as permissive for insert to public
  with check ((auth.uid())::text = user_id);

create policy "Users can update own endurance rep breakdowns" on public."endurance_breakdown"
  as permissive for update to public
  using ((auth.uid())::text = user_id);

create policy "Users can view own endurance rep breakdowns" on public."endurance_breakdown"
  as permissive for select to public
  using ((auth.uid())::text = user_id);

create policy "Users can delete own endurance profiles" on public."endurance_profiles"
  as permissive for delete to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can insert own endurance profiles" on public."endurance_profiles"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update own endurance profiles" on public."endurance_profiles"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view own endurance profiles" on public."endurance_profiles"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can delete own endurance sessions" on public."endurance_sessions"
  as permissive for delete to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can insert own endurance sessions" on public."endurance_sessions"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update own endurance sessions" on public."endurance_sessions"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view own endurance sessions" on public."endurance_sessions"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can delete own max pull sessions" on public."maxpull_sessions"
  as permissive for delete to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can insert own max pull sessions" on public."maxpull_sessions"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update own max pull sessions" on public."maxpull_sessions"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view own max pull sessions" on public."maxpull_sessions"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can delete their own sustainable sessions" on public."sustainable_sessions"
  as permissive for delete to public
  using (auth.uid() = user_id);

create policy "Users can insert their own sustainable sessions" on public."sustainable_sessions"
  as permissive for insert to public
  with check (auth.uid() = user_id);

create policy "Users can select their own sustainable sessions" on public."sustainable_sessions"
  as permissive for select to public
  using (auth.uid() = user_id);

create policy "Users can update their own sustainable sessions" on public."sustainable_sessions"
  as permissive for update to public
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete own training breakdowns" on public."training_breakdown"
  as permissive for delete to public
  using (auth.uid() = user_id);

create policy "Users can insert own training breakdowns" on public."training_breakdown"
  as permissive for insert to public
  with check (auth.uid() = user_id);

create policy "Users can view own training breakdowns" on public."training_breakdown"
  as permissive for select to public
  using (auth.uid() = user_id);

create policy "Users can delete their own devices" on public."training_devices"
  as permissive for delete to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can insert their own devices" on public."training_devices"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update their own devices" on public."training_devices"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view their own devices" on public."training_devices"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can delete own training profiles" on public."training_profiles"
  as permissive for delete to public
  using (auth.uid() = user_id);

create policy "Users can insert own training profiles" on public."training_profiles"
  as permissive for insert to public
  with check (auth.uid() = user_id);

create policy "Users can update own training profiles" on public."training_profiles"
  as permissive for update to public
  using (auth.uid() = user_id);

create policy "Users can view own training profiles" on public."training_profiles"
  as permissive for select to public
  using (auth.uid() = user_id);

create policy "Users can delete own training sessions" on public."training_session"
  as permissive for delete to public
  using (auth.uid() = user_id);

create policy "Users can insert own training sessions" on public."training_session"
  as permissive for insert to public
  with check (auth.uid() = user_id);

create policy "Users can update own training sessions" on public."training_session"
  as permissive for update to public
  using (auth.uid() = user_id);

create policy "Users can view own training sessions" on public."training_session"
  as permissive for select to public
  using (auth.uid() = user_id);

create policy "Users can insert own profile" on public."user_profiles"
  as permissive for insert to authenticated
  with check (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can update own profile" on public."user_profiles"
  as permissive for update to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Users can view own profile" on public."user_profiles"
  as permissive for select to authenticated
  using (( SELECT auth.uid() AS uid) = user_id);

create policy "Allow authenticated upload to profile-pictures 1skn4k9_0" on storage."objects"
  as permissive for insert to authenticated
  with check (bucket_id = 'profile-pictures'::text);

create policy "Allow public listing of firmware files" on storage."objects"
  as permissive for select to public
  using (bucket_id = 'firmware-files'::text);

create policy "Authenticated users can update profile pictures" on storage."objects"
  as permissive for update to public
  using ((bucket_id = 'profile-pictures'::text) AND (auth.role() = 'authenticated'::text));

create policy "Authenticated users can upload profile pictures" on storage."objects"
  as permissive for insert to public
  with check ((bucket_id = 'profile-pictures'::text) AND (auth.uid() IS NOT NULL));

create policy "Public read access" on storage."objects"
  as permissive for select to public
  using (bucket_id = 'profile-pictures'::text);

create policy "Users can delete profile pictures" on storage."objects"
  as permissive for delete to public
  using ((bucket_id = 'profile-pictures'::text) AND (auth.uid() IS NOT NULL));

-- Storage buckets
-- bucket firmware-files: public=true, file_size_limit=null, allowed_mime_types=null
-- bucket profile-pictures: public=true, file_size_limit=null, allowed_mime_types=null

-- Functions with security impact
CREATE OR REPLACE FUNCTION public.check_username_availability(input_username text)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
BEGIN
  -- Return true if username is available (not found in database)
  RETURN NOT EXISTS (
    SELECT 1 FROM public.user_profiles 
    WHERE LOWER(username) = LOWER(input_username)
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.create_default_endurance_profile(user_uuid uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
    profile_id UUID;
BEGIN
    INSERT INTO endurance_profiles (
        user_id,
        name,
        max_power_percentage,
        work_duration_seconds,
        rest_duration_seconds,
        reps,
        sets,
        rest_between_sets_seconds,
        target_hands,
        power_mode,
        manual_power_kg,
        is_default
    ) VALUES (
        user_uuid,
        'Endurance (Aerobic Capacity) — Intervals',
        40,
        40,
        20,
        12,
        2,
        300,
        'both',
        'percentMaxPull',
        20,
        TRUE
    ) RETURNING id INTO profile_id;
    
    RETURN profile_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.delete_user_account()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
  DECLARE
    current_user_id UUID;
  BEGIN
    -- Get the currently authenticated user ID
    current_user_id := auth.uid();

    -- Security check: ensure user is authenticated
    IF current_user_id IS NULL THEN
      RAISE EXCEPTION 'User must be authenticated to delete account';
    END IF;

    -- Delete from all tables using the authenticated user's ID only
    DELETE FROM endurance_sessions WHERE user_id = current_user_id;
    DELETE FROM endurance_profiles WHERE user_id = current_user_id;
    DELETE FROM maxpull_sessions WHERE user_id = current_user_id;
    DELETE FROM training_devices WHERE user_id = current_user_id;
    DELETE FROM climbing_metrics WHERE user_id = current_user_id;
    DELETE FROM user_profiles WHERE user_id = current_user_id;

    -- Finally delete the auth user (only their own account)
    DELETE FROM auth.users WHERE id = current_user_id;
  END;
  $function$;
