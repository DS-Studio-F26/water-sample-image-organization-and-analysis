-- =============================================================================
-- 008_keep_alive.sql -- a public ping that keeps the free project awake
--
-- Idempotent, like the others. Applied by apply_migrations.py after 007.
--
-- Supabase pauses a free project after about 7 days without database
-- activity. The image Worker (ProjectCode/worker/) calls keep_alive() on a
-- schedule (wrangler.toml [triggers]) so a quiet week, like a break, doesn't
-- take the site down.
--
-- Since 007 a visitor who isn't signed in can read nothing, so the Worker's
-- publishable key needs this one function. It reads one row of folders, so a
-- real query reaches Postgres, and answers only true or false: it reveals
-- nothing about the catalog.
-- =============================================================================

create or replace function public.keep_alive()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.folders);
$$;

revoke all on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon, authenticated;
