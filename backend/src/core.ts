export const MAX_DAILY_PUNYA = 2500;
export const MAX_TOTAL_PUNYA = 10000000;

export interface SyncInput {
  deviceId: string;
  displayName: string;
  avatarIndex: number;
  region: string;
  streak: number;
  totalMalas: number;
  totalPunya: number;
  dailyPunya: number;
}

export function computeIstDayKey(nowMs: number = Date.now()): string {
  const istMs = nowMs + 19800 * 1000; // UTC+05:30
  const d = new Date(istMs);
  const y = d.getUTCFullYear();
  const m = String(d.getUTCMonth() + 1).padStart(2, '0');
  const day = String(d.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function computeIstWeekKey(nowMs: number = Date.now()): string {
  const istMs = nowMs + 19800 * 1000;
  const d = new Date(istMs);
  const dayOfWeek = d.getUTCDay(); // 0=Sun..6=Sat
  const diffToMonday = dayOfWeek === 0 ? -6 : 1 - dayOfWeek;
  const monday = new Date(
    Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() + diffToMonday),
  );
  const y = monday.getUTCFullYear();
  const m = String(monday.getUTCMonth() + 1).padStart(2, '0');
  const day = String(monday.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function rankTitleForStreak(streak: number): string {
  if (streak >= 108) return 'Tapasvi';
  if (streak >= 21) return 'Sadhaka';
  if (streak >= 7) return 'Nishtha';
  if (streak >= 3) return 'Arambha';
  return 'Jijnasu';
}

export function sanitizeSyncInput(raw: unknown): SyncInput | null {
  if (!raw || typeof raw !== 'object') return null;
  const obj = raw as Record<string, unknown>;
  const deviceId = typeof obj.deviceId === 'string' ? obj.deviceId.trim() : '';
  if (deviceId.length < 8 || deviceId.length > 80) return null;

  const rawName = typeof obj.displayName === 'string' ? obj.displayName.trim() : '';
  const displayName = (rawName.slice(0, 28) || 'Seeker').replace(/[\r\n\t]+/g, ' ');

  const avatarIndex = Math.max(0, Math.min(5, Math.trunc(Number(obj.avatarIndex) || 0)));
  const rawRegion = typeof obj.region === 'string' ? obj.region.trim() : '';
  const region = rawRegion.slice(0, 32) || 'North India';
  const streak = Math.max(0, Math.min(36500, Math.trunc(Number(obj.streak) || 0)));
  const totalMalas = Math.max(0, Math.min(100000, Math.trunc(Number(obj.totalMalas) || 0)));
  const totalPunya = Math.max(0, Math.min(MAX_TOTAL_PUNYA, Math.trunc(Number(obj.totalPunya) || 0)));
  const dailyPunya = Math.max(0, Math.min(MAX_DAILY_PUNYA, Math.trunc(Number(obj.dailyPunya) || 0)));

  return {
    deviceId,
    displayName,
    avatarIndex,
    region,
    streak,
    totalMalas,
    totalPunya,
    dailyPunya,
  };
}
