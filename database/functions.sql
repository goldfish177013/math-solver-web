-- =====================================================================
-- Math Solver: helper functions for username login and account deletion
-- Run once in the Supabase SQL Editor, after schema.sql and policies.sql.
-- =====================================================================

-- Check whether a username is still free (used on sign-up)
create or replace function public.username_available(p_username text)
returns boolean language sql security definer set search_path = public, auth as $$
  select not exists (
    select 1 from auth.users
    where lower(raw_user_meta_data->>'username') = lower(p_username));
$$;

-- Find the email that belongs to a username (used to log in with a username)
create or replace function public.email_for_username(p_username text)
returns text language sql security definer set search_path = public, auth as $$
  select email::text from auth.users
  where lower(raw_user_meta_data->>'username') = lower(p_username)
  limit 1;
$$;

grant execute on function public.username_available(text),
                          public.email_for_username(text) to anon, authenticated;

-- Delete the signed-in user's own account ("Delete account" button).
-- If it fails on a foreign key, set ON DELETE CASCADE on tables that reference auth.users.
create or replace function public.delete_my_account()
returns void language sql security definer set search_path = public, auth as $$
  delete from auth.users where id = auth.uid();
$$;
grant execute on function public.delete_my_account() to authenticated;
