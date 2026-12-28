import {
  computeIstDayKey,
  computeIstWeekKey,
  rankTitleForStreak,
  sanitizeSyncInput,
} from './core';

type LeaderboardPeriod = 'daily' | 'weekly' | 'all_time';

interface SeekerRow {
  device_id: string;
  display_name: string;
  avatar_index: number;
  region: string;
  rank_title: string;
  streak: number;
  total_malas: number;
  total_punya: number;
  daily_punya: number;
  weekly_punya: number;
  last_daily_date: string;
  last_weekly_key: string;
  updated_at: number;
}

const CORS_HEADERS: Record<string, string> = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

function jsonResponse(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      ...CORS_HEADERS,
    },
  });
}

function scoreColumn(period: LeaderboardPeriod): string {
  if (period === 'weekly') return 'weekly_punya';
  if (period === 'all_time') return 'total_punya';
  return 'daily_punya';
}

function mapEntry(row: SeekerRow, rank: number, period: LeaderboardPeriod, callerId: string) {
  const score =
    period === 'weekly'
      ? row.weekly_punya
      : period === 'all_time'
        ? row.total_punya
        : row.daily_punya;
  return {
    rank,
    deviceId: row.device_id,
    displayName: row.display_name,
    avatarIndex: row.avatar_index,
    region: row.region,
    rankTitle: row.rank_title,
    streak: row.streak,
    totalMalas: row.total_malas,
    score,
    isCurrentUser: row.device_id === callerId,
  };
}

export async function handleSync(request: Request, env: Env): Promise<Response> {
  const contentLength = Number(request.headers.get('content-length') || '0');
  if (contentLength > 8192) {
    return jsonResponse({ ok: false, error: 'Payload too large' }, 413);
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ ok: false, error: 'Invalid JSON body' }, 400);
  }

  const input = sanitizeSyncInput(body);
  if (!input) {
    return jsonResponse({ ok: false, error: 'Invalid seeker payload' }, 400);
  }

  const nowMs = Date.now();
  const istDay = computeIstDayKey(nowMs);
  const istWeek = computeIstWeekKey(nowMs);
  const rankTitle = rankTitleForStreak(input.streak);

  const existing = await env.DB.prepare(
    'SELECT * FROM seekers WHERE device_id = ?',
  )
    .bind(input.deviceId)
    .first<SeekerRow>();

  let nextDaily = input.dailyPunya;
  let nextWeekly = input.dailyPunya;
  if (existing) {
    const prevDaily = existing.last_daily_date === istDay ? existing.daily_punya : 0;
    const prevWeekly = existing.last_weekly_key === istWeek ? existing.weekly_punya : 0;
    nextDaily = Math.max(prevDaily, input.dailyPunya);
    const deltaToday = Math.max(0, nextDaily - prevDaily);
    nextWeekly = prevWeekly + deltaToday;
  }

  const nextTotal = existing
    ? Math.max(existing.total_punya, input.totalPunya)
    : input.totalPunya;

  await env.DB.prepare(
    `INSERT INTO seekers (
      device_id, display_name, avatar_index, region, rank_title,
      streak, total_malas, total_punya, daily_punya, weekly_punya,
      last_daily_date, last_weekly_key, updated_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ON CONFLICT(device_id) DO UPDATE SET
      display_name = excluded.display_name,
      avatar_index = excluded.avatar_index,
      region = excluded.region,
      rank_title = excluded.rank_title,
      streak = excluded.streak,
      total_malas = MAX(seekers.total_malas, excluded.total_malas),
      total_punya = excluded.total_punya,
      daily_punya = excluded.daily_punya,
      weekly_punya = excluded.weekly_punya,
      last_daily_date = excluded.last_daily_date,
      last_weekly_key = excluded.last_weekly_key,
      updated_at = excluded.updated_at`,
  )
    .bind(
      input.deviceId,
      input.displayName,
      input.avatarIndex,
      input.region,
      rankTitle,
      input.streak,
      input.totalMalas,
      nextTotal,
      nextDaily,
      nextWeekly,
      istDay,
      istWeek,
      nowMs,
    )
    .run();

  const dailyRankRow = await env.DB.prepare(
    `SELECT COUNT(*) + 1 AS rk FROM seekers
     WHERE last_daily_date = ? AND (daily_punya > ? OR (daily_punya = ? AND streak > ?))`,
  )
    .bind(istDay, nextDaily, nextDaily, input.streak)
    .first<{ rk: number }>();

  console.log(
    JSON.stringify({
      message: 'seeker_synced',
      deviceId: input.deviceId,
      istDay,
      dailyPunya: nextDaily,
      dailyRank: dailyRankRow?.rk ?? 1,
    }),
  );

  return jsonResponse({
    ok: true,
    istDate: istDay,
    dailyPunya: nextDaily,
    weeklyPunya: nextWeekly,
    totalPunya: nextTotal,
    dailyRank: dailyRankRow?.rk ?? 1,
  });
}

export async function handleLeaderboard(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);
  const rawPeriod = url.searchParams.get('period') || 'daily';
  const period: LeaderboardPeriod =
    rawPeriod === 'weekly' || rawPeriod === 'all_time' ? rawPeriod : 'daily';
  const callerId = (url.searchParams.get('deviceId') || '').trim();
  const limit = Math.max(1, Math.min(100, Number(url.searchParams.get('limit') || 50)));

  const istDay = computeIstDayKey();
  const istWeek = computeIstWeekKey();
  const col = scoreColumn(period);

  const filterClause =
    period === 'daily'
      ? 'WHERE last_daily_date = ?'
      : period === 'weekly'
        ? 'WHERE last_weekly_key = ?'
        : '';

  const topStmt = filterClause
    ? env.DB.prepare(
        `SELECT * FROM seekers ${filterClause}
         ORDER BY ${col} DESC, streak DESC, total_punya DESC
         LIMIT ?`,
      ).bind(period === 'daily' ? istDay : istWeek, limit)
    : env.DB.prepare(
        `SELECT * FROM seekers
         ORDER BY ${col} DESC, streak DESC, total_malas DESC
         LIMIT ?`,
      ).bind(limit);

  const topRes = await topStmt.all<SeekerRow>();
  const rows = topRes.results ?? [];
  const entries = rows.map((row, idx) => mapEntry(row, idx + 1, period, callerId));

  const countStmt = filterClause
    ? env.DB.prepare(`SELECT COUNT(*) AS total FROM seekers ${filterClause}`).bind(
        period === 'daily' ? istDay : istWeek,
      )
    : env.DB.prepare('SELECT COUNT(*) AS total FROM seekers');
  const countRow = await countStmt.first<{ total: number }>();

  let callerEntry = entries.find((e) => e.deviceId === callerId) ?? null;
  if (!callerEntry && callerId) {
    const callerRow = await env.DB.prepare(
      'SELECT * FROM seekers WHERE device_id = ?',
    )
      .bind(callerId)
      .first<SeekerRow>();
    if (callerRow) {
      const callerScore =
        period === 'weekly'
          ? callerRow.last_weekly_key === istWeek
            ? callerRow.weekly_punya
            : 0
          : period === 'all_time'
            ? callerRow.total_punya
            : callerRow.last_daily_date === istDay
              ? callerRow.daily_punya
              : 0;
      const rkStmt = filterClause
        ? env.DB.prepare(
            `SELECT COUNT(*) + 1 AS rk FROM seekers ${filterClause}
             AND (${col} > ? OR (${col} = ? AND streak > ?))`,
          ).bind(
            period === 'daily' ? istDay : istWeek,
            callerScore,
            callerScore,
            callerRow.streak,
          )
        : env.DB.prepare(
            `SELECT COUNT(*) + 1 AS rk FROM seekers
             WHERE (${col} > ? OR (${col} = ? AND streak > ?))`,
          ).bind(callerScore, callerScore, callerRow.streak);
      const rkRow = await rkStmt.first<{ rk: number }>();
      callerEntry = {
        rank: rkRow?.rk ?? (countRow?.total ?? 0) + 1,
        deviceId: callerRow.device_id,
        displayName: callerRow.display_name,
        avatarIndex: callerRow.avatar_index,
        region: callerRow.region,
        rankTitle: callerRow.rank_title,
        streak: callerRow.streak,
        totalMalas: callerRow.total_malas,
        score: callerScore,
        isCurrentUser: true,
      };
    }
  }

  return jsonResponse({
    ok: true,
    period,
    istDate: istDay,
    istWeek,
    totalParticipants: countRow?.total ?? entries.length,
    entries,
    callerEntry,
  });
}

export async function runDailyRollover(env: Env, nowMs = Date.now()): Promise<void> {
  const todayIst = computeIstDayKey(nowMs);
  const currentWeek = computeIstWeekKey(nowMs);
  const yesterdayIst = computeIstDayKey(nowMs - 24 * 3600 * 1000);

  const winners = await env.DB.prepare(
    `SELECT * FROM seekers WHERE last_daily_date = ?
     ORDER BY daily_punya DESC, streak DESC LIMIT 3`,
  )
    .bind(yesterdayIst)
    .all<SeekerRow>();

  const topRows = winners.results ?? [];
  for (let i = 0; i < topRows.length; i++) {
    const w = topRows[i];
    await env.DB.prepare(
      `INSERT OR REPLACE INTO daily_snapshots (
        snapshot_date, period, rank, device_id, display_name,
        avatar_index, score, streak, created_at
      ) VALUES (?, 'daily', ?, ?, ?, ?, ?, ?, ?)`,
    )
      .bind(
        yesterdayIst,
        i + 1,
        w.device_id,
        w.display_name,
        w.avatar_index,
        w.daily_punya,
        w.streak,
        nowMs,
      )
      .run();
  }

  await env.DB.prepare(
    `UPDATE seekers SET daily_punya = 0 WHERE last_daily_date != ?`,
  )
    .bind(todayIst)
    .run();

  await env.DB.prepare(
    `UPDATE seekers SET weekly_punya = 0 WHERE last_weekly_key != ?`,
  )
    .bind(currentWeek)
    .run();

  console.log(
    JSON.stringify({
      message: 'daily_leaderboard_rollover',
      archivedDate: yesterdayIst,
      winnersCount: topRows.length,
      todayIst,
      currentWeek,
    }),
  );
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    const url = new URL(request.url);
    try {
      if (url.pathname === '/v1/health' && request.method === 'GET') {
        return jsonResponse({
          ok: true,
          service: 'dharma-daily-api',
          istDate: computeIstDayKey(),
        });
      }
      if (url.pathname === '/v1/sync' && request.method === 'POST') {
        return await handleSync(request, env);
      }
      if (url.pathname === '/v1/leaderboard' && request.method === 'GET') {
        return await handleLeaderboard(request, env);
      }
      return jsonResponse({ ok: false, error: 'Not found' }, 404);
    } catch (e) {
      console.error(
        JSON.stringify({
          message: 'worker_request_failed',
          path: url.pathname,
          error: e instanceof Error ? e.message : String(e),
        }),
      );
      return jsonResponse({ ok: false, error: 'Internal server error' }, 500);
    }
  },

  async scheduled(
    _controller: ScheduledController,
    env: Env,
    ctx: ExecutionContext,
  ): Promise<void> {
    ctx.waitUntil(runDailyRollover(env));
  },
} satisfies ExportedHandler<Env>;
