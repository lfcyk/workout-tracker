-- Sign-up approval (temporary). Run once in the Supabase SQL Editor, after schema.sql.
--
-- Everyone who signs up gets a row in wt_members with approved = false and cannot
-- read or save any data until you approve them. Everyone who already has an account
-- when you run this (you) is approved automatically.
--
-- To approve someone: Table Editor > wt_members > set "approved" to true.
-- Or in SQL:  update public.wt_members set approved = true where email = 'name@example.com';
--
-- To turn approval off later, run the block at the bottom of this file.

create table if not exists public.wt_members (
  user_id uuid primary key references auth.users (id) on delete cascade,
  email text,
  approved boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.wt_members enable row level security;

-- Each person can see only their own membership row, and nobody can change it from the app.
drop policy if exists "read own membership" on public.wt_members;
create policy "read own membership" on public.wt_members
  for select to authenticated using ((select auth.uid()) = user_id);
grant select on public.wt_members to authenticated;

-- Existing accounts are approved.
insert into public.wt_members (user_id, email, approved)
select id, email, true from auth.users
on conflict (user_id) do nothing;

-- New accounts start unapproved.
create or replace function public.wt_on_signup() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.wt_members (user_id, email) values (new.id, new.email)
  on conflict (user_id) do nothing;
  return new;
end $$;

drop trigger if exists wt_on_signup on auth.users;
create trigger wt_on_signup after insert on auth.users
  for each row execute function public.wt_on_signup();

create or replace function public.wt_is_approved() returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select approved from public.wt_members where user_id = auth.uid()), false);
$$;

-- Data rules now also require approval.
drop policy if exists "own state" on public.wt_state;
create policy "own state" on public.wt_state
  for all to authenticated
  using ((select auth.uid()) = user_id and (select public.wt_is_approved()))
  with check ((select auth.uid()) = user_id and (select public.wt_is_approved()));

drop policy if exists "own workouts" on public.wt_workouts;
create policy "own workouts" on public.wt_workouts
  for all to authenticated
  using ((select auth.uid()) = user_id and (select public.wt_is_approved()))
  with check ((select auth.uid()) = user_id and (select public.wt_is_approved()));

-- ---------------------------------------------------------------------------
-- To turn approval off (everyone who signs in can sync), run only this:
--
-- create or replace function public.wt_is_approved() returns boolean
-- language sql stable as $$ select true $$;
