# Cloudflare Workers + D1 Daily Leaderboard Implementation Plan

**Goal:** Add a zero-maintenance Cloudflare Workers + D1 SQLite backend with midnight IST cron rollover and a Frost Glass Leaderboard screen in Flutter with offline-queued sync.

## Architecture
- `backend/`: Cloudflare Worker (`TypeScript`), D1 SQLite (`migrations/0001_init.sql`), scheduled daily cron (`30 18 * * *` UTC = 00:00 IST), structured JSON logs & traces enabled (`observability`).
- `lib/services/leaderboard_service.dart`: REST sync (`POST /v1/sync`, `GET /v1/leaderboard`) with `SharedPreferences` cache & offline queue retry.
- `lib/screens/leaderboard_screen.dart`: `Daily` / `Weekly` / `All-Time` tabs, Top-3 Podium, ranked list, pinned caller rank bar.
