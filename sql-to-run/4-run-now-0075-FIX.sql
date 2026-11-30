-- 0075_restore_is_admin.sql
--
-- Undo a regression that 0074 introduced. Run this now if you have run 0074.
--
-- WHAT 0074 DID WRONG. It opened with:
--
--     create or replace function public.is_admin() ...
--       where p.id = auth.uid() and p.role = 'admin'
--
-- written as though it were defining a new helper. It was not. is_admin()
-- has existed since 0001, and 0064_social_pipeline.sql had already settled
-- its definition as:
--
--     where p.id = auth.uid() and p.role in ('admin', 'crush_admin')
--
-- "create or replace" does not warn you that something was there. So 0074
-- silently dropped 'crush_admin' from the definition, and with it every
-- permission any crush_admin held — not only in 0074's own policies, but in
-- 0002's public_pages_owner and disclosures policies, 0073's
-- "admins read transcripts", and anything else calling is_admin().
--
-- The lineage, for the record:
--   0001  role = 'crush_admin'
--   0017  added an overload is_admin(uid uuid) using role = 'admin'
--   0064  unified the no-argument form to in ('admin', 'crush_admin')
--   0074  reverted it to 'admin' alone   <- the mistake
--   0075  restores 0064's definition     <- this file
--
-- This restores 0064 exactly. It does not invent a third behaviour.
--
-- Safe to run more than once, and safe to run even if 0074 was never
-- applied: it simply reasserts the definition 0064 already set.

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role in ('admin', 'crush_admin')
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 0073's transcripts policy inlines the same check rather than calling the
-- function, and it too was written with role = 'admin' only. Point it at the
-- function so there is one definition of "admin" in the database instead of
-- two that can drift apart.
drop policy if exists "admins read transcripts" on public.chat_transcripts;
create policy "admins read transcripts" on public.chat_transcripts
  for select to authenticated
  using (public.is_admin());


-- ── Check: who holds an admin-ish role, and does the function agree? ───────
-- Read-only. Run it and read the output.
--
--   role_counts  tells you whether any crush_admin rows exist at all. If the
--                count is 0, the 0074 regression affected nobody and this
--                file is just hygiene.
--
-- (This runs as you in the SQL editor, which bypasses RLS, so it sees every
-- row regardless of the lockdown.)

select role, count(*) as accounts
from public.profiles
group by role
order by accounts desc;
