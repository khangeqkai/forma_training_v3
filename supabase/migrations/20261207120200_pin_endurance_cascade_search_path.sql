-- delete_user_account now runs with search_path = '' (20261207120100). The
-- endurance_sessions rows it removes by cascade fire this trigger, which
-- inherited that empty search_path and named endurance_breakdown without a
-- schema, so account deletion failed for every user with endurance sessions.
-- Pin the trigger's own search_path and qualify the table.
create or replace function public.cascade_delete_endurance_breakdown()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  delete from public.endurance_breakdown
  where endurance_session_id = old.timestamp_id;

  return old;
end;
$$;
