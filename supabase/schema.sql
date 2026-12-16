-- Run this once in the Supabase SQL editor.

create table if not exists public.wt_state (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.wt_workouts (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  data jsonb not null,
  start_at timestamptz,
  primary key (user_id, id)
);

alter table public.wt_state enable row level security;
alter table public.wt_workouts enable row level security;

drop policy if exists "own state" on public.wt_state;
create policy "own state" on public.wt_state
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "own workouts" on public.wt_workouts;
create policy "own workouts" on public.wt_workouts
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Let signed-in users reach the tables through the API. Row level security above
-- still limits each person to their own rows. (Newer Supabase projects don't
-- grant this automatically.)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.wt_state to authenticated;
grant select, insert, update, delete on public.wt_workouts to authenticated;
