-- =====================================================================
-- Math Solver: Row Level Security (RLS) policies
-- Rule: a signed-in user can only access their own data.
-- Anonymous (not signed-in) users have no access to the tables.
-- =====================================================================

-- Make sure RLS is on for every table
alter table public.profiles enable row level security;
alter table public.courses  enable row level security;
alter table public.chats    enable row level security;
alter table public.messages enable row level security;

-- Remove old policies from earlier versions (safe to re-run)
drop policy if exists "courses_all" on public.courses;
drop policy if exists "chats_all" on public.chats;
drop policy if exists "messages_all" on public.messages;
drop policy if exists "chat_images_upload" on storage.objects;

drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
drop policy if exists "courses_own" on public.courses;
drop policy if exists "chats_own" on public.chats;
drop policy if exists "messages_own" on public.messages;
drop policy if exists "chat_images_upload_own" on storage.objects;

-- Anonymous role gets no table access at all
revoke all on public.profiles, public.courses, public.chats, public.messages from anon;

-- Profiles: read and update only your own profile
create policy "profiles_select_own" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Courses: full access only to your own courses
create policy "courses_own" on public.courses
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Chats: full access only to your own chats
create policy "chats_own" on public.chats
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Messages: access only to messages that belong to one of your chats
create policy "messages_own" on public.messages
  for all to authenticated
  using (exists (
    select 1 from public.chats c
    where c.id = messages.chat_id and c.user_id = (select auth.uid())))
  with check (exists (
    select 1 from public.chats c
    where c.id = messages.chat_id and c.user_id = (select auth.uid())));

-- Storage: upload images to the 'chat-images' bucket only inside your own folder
-- (bucket 'chat-images' is created in the Supabase dashboard: Storage > New bucket)
create policy "chat_images_upload_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'chat-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Optional check: list the policies on storage objects
-- select policyname, cmd, roles, with_check
-- from pg_policies
-- where schemaname = 'storage' and tablename = 'objects';
