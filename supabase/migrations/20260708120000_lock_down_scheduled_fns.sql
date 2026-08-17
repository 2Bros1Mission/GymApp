-- SECURITY FIX — revoke public EXECUTE on the five scheduled challenge functions.
--
-- The functions in 20260606120000_challenges_scheduled_fns.sql are
-- SECURITY DEFINER and were created WITHOUT an EXECUTE revoke. PostgreSQL
-- grants EXECUTE to PUBLIC by default, and PostgREST exposes public-schema
-- functions as RPC endpoints reachable by the `anon` and `authenticated`
-- roles (both members of PUBLIC). The app's anon key ships in the client
-- bundle, so BEFORE this migration any unauthenticated caller could invoke:
--
--     POST /rest/v1/rpc/reset_monthly_challenges
--
-- Called ad-hoc mid-month, reset_monthly_challenges() archives the running
-- month's standings as "final" and zeroes every user's leaderboard points —
-- permanent data destruction. The other four allow unauthorized leaderboard
-- refresh, challenge expiry, and daily/weekly resets (griefing / state
-- corruption).
--
-- These functions are meant to run ONLY from the elevated scheduled-job
-- connection (the #135 pg_cron replacement: a GitHub Actions job connecting
-- with SUPABASE_DB_PASSWORD, the same credential migrations.yml already
-- uses). The function owner (postgres) retains EXECUTE regardless of these
-- revokes, so the scheduled job is unaffected — only PUBLIC/anon/authenticated
-- lose access.
--
-- Idempotent: revoking an absent grant is a no-op, so this is safe to re-run.

revoke execute on function public.reset_daily_challenges()        from public, anon, authenticated;
revoke execute on function public.reset_weekly_challenges()       from public, anon, authenticated;
revoke execute on function public.reset_monthly_challenges()      from public, anon, authenticated;
revoke execute on function public.complete_expired_challenges()   from public, anon, authenticated;
revoke execute on function public.refresh_leaderboard_snapshot()  from public, anon, authenticated;
