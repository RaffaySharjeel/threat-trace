import crypto from 'node:crypto';
import { cookies } from 'next/headers';
import { query } from '@/lib/db';

const COOKIE_NAME = 'tt_session';

function getSecret() {
  return process.env.AUTH_SECRET || process.env.DB_PASSWORD || 'threattrace-local-secret';
}

export function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, 64).toString('hex');
  return `scrypt:${salt}:${derived}`;
}

export function verifyPassword(password, storedHash) {
  if (!storedHash) return false;
  if (storedHash.startsWith('scrypt:')) {
    const [, salt, hash] = storedHash.split(':');
    if (!salt || !hash) return false;
    const derived = crypto.scryptSync(password, salt, 64);
    const expected = Buffer.from(hash, 'hex');
    return derived.length === expected.length && crypto.timingSafeEqual(derived, expected);
  }
  return password === storedHash;
}

export function createSessionToken(userId) {
  const payload = Buffer.from(
    JSON.stringify({ uid: userId, iat: Date.now() })
  ).toString('base64url');
  const sig = crypto
    .createHmac('sha256', getSecret())
    .update(payload)
    .digest('base64url');
  return `${payload}.${sig}`;
}

export function verifySessionToken(token) {
  if (!token || !token.includes('.')) return null;
  const [payload, sig] = token.split('.');
  const expected = crypto
    .createHmac('sha256', getSecret())
    .update(payload)
    .digest('base64url');
  if (sig.length !== expected.length) return null;
  if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) return null;
  try {
    const data = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    return data?.uid ? Number(data.uid) : null;
  } catch {
    return null;
  }
}

export async function getSessionUser() {
  const cookieStore = await cookies();
  const token = cookieStore.get(COOKIE_NAME)?.value;
  const userId = verifySessionToken(token);
  if (!userId) return null;

  const result = await query(
    `
    SELECT
      u.UserID,
      u.FullName,
      u.Email,
      u.Department,
      u.IsActive,
      u.LastLoginAt,
      COALESCE(r.RoleName, u.Role, N'Analyst') AS RoleName
    FROM dbo.Users u
    LEFT JOIN dbo.Roles r ON u.RoleID = r.RoleID
    WHERE u.UserID = @userId
    `,
    { userId }
  );

  const user = result.recordset[0];
  if (!user || !user.IsActive) return null;
  return user;
}

export { COOKIE_NAME };
