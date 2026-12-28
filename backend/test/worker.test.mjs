import test from 'node:test';
import assert from 'node:assert/strict';
import {
  computeIstDayKey,
  computeIstWeekKey,
  rankTitleForStreak,
  sanitizeSyncInput,
  MAX_DAILY_PUNYA,
} from '../src/core.ts';

test('computeIstDayKey shifts UTC+05:30 accurately across midnight rollover', () => {
  // 2026-12-28 18:35 UTC == 2026-12-29 00:05 IST
  const ms = Date.UTC(2026, 11, 28, 18, 35, 0);
  assert.equal(computeIstDayKey(ms), '2026-12-29');

  // 2026-12-28 18:25 UTC == 2026-12-28 23:55 IST
  const beforeMidnightMs = Date.UTC(2026, 11, 28, 18, 25, 0);
  assert.equal(computeIstDayKey(beforeMidnightMs), '2026-12-28');
});

test('computeIstWeekKey anchors weeks to Monday IST', () => {
  // 2026-12-28 is Monday IST -> week key 2026-12-28
  const monMs = Date.UTC(2026, 11, 28, 6, 0, 0);
  assert.equal(computeIstWeekKey(monMs), '2026-12-28');

  // 2027-01-03 is Sunday IST -> same week starting 2026-12-28
  const sunMs = Date.UTC(2027, 0, 3, 6, 0, 0);
  assert.equal(computeIstWeekKey(sunMs), '2026-12-28');
});

test('sanitizeSyncInput caps daily Punya and cleans displayName', () => {
  assert.equal(sanitizeSyncInput({ deviceId: 'short' }), null);

  const sanitized = sanitizeSyncInput({
    deviceId: 'dd-device-12345678',
    displayName: '  Arjun\nSharma  ',
    avatarIndex: 99,
    streak: 14,
    totalMalas: 3,
    totalPunya: 500,
    dailyPunya: 999999,
  });

  assert.ok(sanitized);
  assert.equal(sanitized.displayName, 'Arjun Sharma');
  assert.equal(sanitized.avatarIndex, 5);
  assert.equal(sanitized.dailyPunya, MAX_DAILY_PUNYA);
  assert.equal(rankTitleForStreak(14), 'Nishtha');
  assert.equal(rankTitleForStreak(108), 'Tapasvi');
});
