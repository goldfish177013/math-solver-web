-- =====================================================================
-- Math Solver: database schema (PostgreSQL on Supabase)
-- Run order: 1) schema.sql   2) policies.sql   3) functions.sql
-- =====================================================================

-- 1. PROFILES: one profile per user, linked to Supabase Auth
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Anonymous',
  created_at timestamptz not null default now()
);

-- 2. COURSES: courses a user studies (e.g. Linear Algebra, Calculus)
create table public.courses (
  id bigint generated always as identity primary key,
  name text not null,
  created_at timestamptz not null default now()
);

-- 3. CHATS: one chat session, belongs to a user and (optionally) a course
create table public.chats (
  id bigint generated always as identity primary key,
  user_id uuid references public.profiles(id) on delete cascade,
  course_id bigint references public.courses(id) on delete set null,
  title text not null default 'New chat',
  created_at timestamptz not null default now()
);

-- 4. MESSAGES: messages inside a chat (from the user or the AI)
create table public.messages (
  id bigint generated always as identity primary key,
  chat_id bigint not null references public.chats(id) on delete cascade,
  role text not null check (role in ('user', 'ai')),
  text text not null default '',
  images text[] not null default '{}',   -- image references stored in the chat-images bucket
  created_at timestamptz not null default now()
);

-- Indexes: load a chat's messages and a user's chats faster
create index idx_messages_chat_id on public.messages(chat_id, created_at);
create index idx_chats_user_id on public.chats(user_id);
create index idx_chats_course_id on public.chats(course_id);

-- 5. Each course belongs to a user; owner defaults to the signed-in user
alter table public.courses
  add column if not exists user_id uuid
  references public.profiles(id) on delete cascade default auth.uid();

alter table public.chats alter column user_id set default auth.uid();

-- 6. Auto-create a profile when a new user signs up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(split_part(new.email, '@', 1), 'Anonymous'));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
