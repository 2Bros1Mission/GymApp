# M2 — Challenge Cron (pg_cron replacement, #135 workaround) Design

**Milestone:** M2 of the launch roadmap. **Tier:** Heavy (security-adjacent — elevated DB connection).
**Pairs with:** PR #167 (lock-down of the scheduled functions). The cron connects as the elevated owner role, so it runs the functions that #167 revoked from `anon`/`authenticated`.

## Goal

Keep the challenge/leaderboard system ticking without Supabase Pro's pg_cron: fire the five scheduled `SECURITY DEFINER` functions on their cadences from a GitHub Actions scheduled workflow, using an elevated DB connection.

## Why GitHub Actions

Chosen over Vercel Cron (free tier caps at once-daily — can't do the 30-min refresh; needs a new service-role secret) and Edge Function + external scheduler (still needs an external scheduler; extra deploy surface). GitHub Actions reuses the CI infrastructure already proven in `migrations.yml`, is free, meets the 30-min cadence, and lives in the repo.

## Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Trigger | `.github/workflows/challenge-cron.yml`, one workflow, five `schedule:` crons | GitHub fires a separate run per matching cron, each carrying `github.event.schedule`; a routing step maps that to the function. |
| Execution | `psql "$SUPABASE_DB_URL" -c "select public.<fn>();"` | The Supabase CLI applies migrations but has no clean "run a function on remote" command. `psql` with the pooler URL is the standard, robust path. |
| Secret | **One new secret: `SUPABASE_DB_URL`** (transaction-pooler connection string) | Embeds `postgres.<ref>` + DB password → the function owner role, which retains EXECUTE after the #167 revoke. Copy-pasted from the dashboard; no new account/service. (`SUPABASE_DB_PASSWORD` alone can't build the pooler host/region — hence the full URL.) |
| Schedules (UTC) | refresh `*/30 * * * *`; expiry `0 * * * *`; daily reset `30 2 * * *`; weekly `30 2 * * 1`; monthly `30 2 1 * *` | Matches #135's intent. Resets at 02:30 UTC land ~04:30/05:30 Sofia — after the 4 AM day boundary in both DST states. Exact-minute precision unneeded: functions are period-keyed + idempotent. |
| Timing jitter | Accepted | GH Actions cron is UTC-only and can be delayed/skipped under load. Every function is idempotent (retry-safe, no-op within a period), so a late/double run is harmless. 30-min/hourly ones self-heal next tick. |
| Manual trigger | `workflow_dispatch` with a `function` choice input | Lets you fire any function on demand to verify it, or catch up a missed reset. This is the practical "test" for cron infra. |
| Concurrency | `group: challenge-cron`, `cancel-in-progress: false` | Serialize overlapping ticks (clean logs); never cancel an in-flight reset. |
| Injection safety | `fn` is only ever one of five hard-coded case arms or a constrained `choice` input | Never arbitrary text, so interpolating into the `select` is safe. |

## Security

- Connects as the elevated owner (`postgres.<ref>` via the pooler URL) → can run the #167-locked functions; `anon`/`authenticated` cannot. The one secret lives only in GitHub Actions, never in the app bundle. No new client-facing surface.
- Failure surfaces as a red run in the Actions tab (GitHub emails on failure).

## Setup (one-time, by the repo owner)

1. Supabase Dashboard → Project Settings → Database → Connection string → **Transaction** (URI, port 6543) → copy.
2. GitHub → repo → Settings → Secrets and variables → Actions → New secret `SUPABASE_DB_URL` = that string.
3. Merge this PR. The schedules activate automatically.

## Verification

- **Manual:** Actions tab → Challenge Cron → Run workflow → pick `refresh_leaderboard_snapshot` → confirm green + the snapshot updates.
- **Security (post-#167):** `curl -X POST "$SUPABASE_URL/rest/v1/rpc/reset_monthly_challenges" -H "apikey: $ANON_KEY"` returns permission-denied (proves anon can't call what the cron can).
- **Scheduled:** after merge, confirm the 30-min refresh run appears in the Actions tab within the hour.

## Affected Files

**New:** `.github/workflows/challenge-cron.yml`, this spec.
No app code, no migration, no npm dependency.

## Out of Scope / Follow-ups

- The eventual "real" answer is Supabase Pro pg_cron (roadmap's paid option) — this workaround defers that cost.
- Broader alerting (beyond GitHub's failure email) — add later if a missed reset ever causes a visible issue.
- Depends on #167 being merged for the security pairing to hold (the workflow runs regardless, but the point is that ONLY it can run these functions once #167 lands).

## References

- Issue #135 (pg_cron jobs, blocked on Pro), #134 (the functions).
- `supabase/migrations/20260606120000_challenges_scheduled_fns.sql` — the five functions + their idempotency guards.
- `.github/workflows/migrations.yml` — the CI DB-connection pattern this mirrors.
- PR #167 — the lock-down this pairs with.
- `docs/superpowers/specs/2026-07-08-launch-roadmap.md` — M2 context.
