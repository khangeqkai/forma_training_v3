-- History marker only: this does nothing when run.
--
-- Production's migration history records version 20261207120000 as applied
-- (marked with `supabase migration repair`), so a file with this version must
-- stay here or `supabase db push` refuses to run. The security rules that were
-- live before 20261207120100_tighten_security.sql are recorded, for reference
-- only, in supabase/reference/security_baseline_2026-12-07.sql.
select 1;
