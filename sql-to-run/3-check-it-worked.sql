-- Did the lockdown take? Read-only — this changes nothing.
--
-- Paste into the Supabase SQL editor and Run. One row per table.
--
-- WHAT YOU WANT TO SEE
--   rls_enabled = true on every row.
--   policies    = 0 is FINE and often correct: RLS on with no policy means
--                 "nobody reaches this except the service role", which is
--                 what we want for personal data.
--   Any row with rls_enabled = false is still open to the public anon key.
--
-- WHY THIS AND NOT A curl: with RLS on and no matching policy, an UPDATE
-- does not fail — the rows are simply invisible to it, so it reports
-- "0 rows changed" and returns HTTP 204. That is the same 204 you get when
-- RLS is off and your filter happened to match nothing. The HTTP check in
-- the earlier README could not tell those apart and should be ignored.
-- pg_class is the authority; ask it instead.

select
  c.relname                                   as table_name,
  c.relrowsecurity                            as rls_enabled,
  count(p.policyname)                         as policies,
  coalesce(string_agg(p.cmd, ', ' order by p.cmd), '—') as commands_allowed
from pg_class c
join pg_namespace n  on n.oid = c.relnamespace
left join pg_policies p
       on p.schemaname = 'public'
      and p.tablename  = c.relname
where n.nspname = 'public'
  and c.relkind = 'r'
group by c.relname, c.relrowsecurity
order by c.relrowsecurity asc, c.relname;


-- ── Second check: can a signed-in agent still escalate themselves? ─────────
-- 0074 revokes column UPDATE on role and current_stars. This lists who may
-- still write those two columns. You want NEITHER anon NOR authenticated to
-- appear. service_role (and the table owner) not appearing here is normal —
-- it bypasses column grants as well as RLS.

select
  table_name,
  column_name,
  grantee,
  privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and table_name   = 'profiles'
  and column_name in ('role', 'current_stars')
  and privilege_type = 'UPDATE'
order by column_name, grantee;
