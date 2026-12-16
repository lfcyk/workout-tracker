-- Approve sign-ups inside the app. Run once in the Supabase SQL Editor, after approval.sql.
-- Then make yourself the admin with the last statement (put your own email in).

alter table public.wt_members add column if not exists is_admin boolean not null default false;

create or replace function public.wt_is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select is_admin from public.wt_members where user_id = auth.uid()), false);
$$;

-- Members see their own row; admins see everyone.
drop policy if exists "read own membership" on public.wt_members;
drop policy if exists "read membership" on public.wt_members;
create policy "read membership" on public.wt_members
  for select to authenticated
  using ((select auth.uid()) = user_id or (select public.wt_is_admin()));

-- Admins can approve, un-approve or decline (delete) other members.
drop policy if exists "admin approves" on public.wt_members;
create policy "admin approves" on public.wt_members
  for update to authenticated
  using ((select public.wt_is_admin()) and user_id <> (select auth.uid()))
  with check ((select public.wt_is_admin()));

drop policy if exists "admin declines" on public.wt_members;
create policy "admin declines" on public.wt_members
  for delete to authenticated
  using ((select public.wt_is_admin()) and user_id <> (select auth.uid()));

-- Only the approved column can be changed from the app, so nobody can make themselves admin.
grant update (approved) on public.wt_members to authenticated;
grant delete on public.wt_members to authenticated;

-- Live alerts in the app when someone signs up.
do $$ begin
  alter publication supabase_realtime add table public.wt_members;
exception when duplicate_object then null; end $$;

-- Make yourself the admin (replace the email with yours):
-- update public.wt_members set is_admin = true, approved = true where email = 'you@example.com';
