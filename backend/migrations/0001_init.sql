-- Dharma Daily Sangha Leaderboard Schema (Cloudflare D1 SQLite)

CREATE TABLE IF NOT EXISTS seekers (
  device_id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL,
  avatar_index INTEGER NOT NULL DEFAULT 0,
  region TEXT NOT NULL DEFAULT 'North India',
  rank_title TEXT NOT NULL DEFAULT 'Jijnasu',
  streak INTEGER NOT NULL DEFAULT 0,
  total_malas INTEGER NOT NULL DEFAULT 0,
  total_punya INTEGER NOT NULL DEFAULT 0,
  daily_punya INTEGER NOT NULL DEFAULT 0,
  weekly_punya INTEGER NOT NULL DEFAULT 0,
  last_daily_date TEXT NOT NULL DEFAULT '',
  last_weekly_key TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_seekers_daily
  ON seekers (daily_punya DESC, streak DESC, total_punya DESC);

CREATE INDEX IF NOT EXISTS idx_seekers_weekly
  ON seekers (weekly_punya DESC, streak DESC, total_punya DESC);

CREATE INDEX IF NOT EXISTS idx_seekers_all_time
  ON seekers (total_punya DESC, streak DESC, total_malas DESC);

CREATE TABLE IF NOT EXISTS daily_snapshots (
  snapshot_date TEXT NOT NULL,
  period TEXT NOT NULL,
  rank INTEGER NOT NULL,
  device_id TEXT NOT NULL,
  display_name TEXT NOT NULL,
  avatar_index INTEGER NOT NULL DEFAULT 0,
  score INTEGER NOT NULL DEFAULT 0,
  streak INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (snapshot_date, period, rank)
);
