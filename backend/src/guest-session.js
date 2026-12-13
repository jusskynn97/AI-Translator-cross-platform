import { createHash, randomBytes } from 'node:crypto';

import { ApiError, readBody } from './api-error.js';

const accessLifetimeSeconds = 900;
const digest = (value) => createHash('sha256').update(value).digest('hex');

export async function guestSession(pool, request, path) {
  const body = await readBody(request, 4096);
  const issue = path === '/api/v1/auth/token/';
  if (issue && (
    typeof body.device_id !== 'string' || !body.device_id.trim() ||
    body.device_id.length > 256 || body.device_id.includes('\x00') ||
    !['ANDROID', 'IOS', 'linux', 'windows', 'macos'].includes(body.platform)
  )) {
    throw new ApiError(400, 'invalid_device', 'A valid device_id and platform are required.');
  }
  if (!issue && (typeof body.refresh !== 'string' || !body.refresh.trim() || body.refresh.length > 256)) {
    throw new ApiError(400, 'invalid_refresh', 'A refresh token is required.');
  }

  const access = randomBytes(32).toString('base64url');
  const refresh = randomBytes(32).toString('base64url');
  const values = [digest(access), digest(refresh), accessLifetimeSeconds];
  const result = issue
    ? await pool.query(
        `INSERT INTO translator_private.guest_sessions
           (access_hash, refresh_hash, access_expires_at, refresh_expires_at, device_id, platform)
         VALUES ($1, $2, now() + $3 * interval '1 second', now() + interval '30 days', $4, $5)
         RETURNING device_id`,
        [...values, body.device_id, body.platform],
      )
    : await pool.query(
        `UPDATE translator_private.guest_sessions
           SET access_hash = $1, refresh_hash = $2,
               access_expires_at = now() + $3 * interval '1 second',
               refresh_expires_at = now() + interval '30 days'
         WHERE refresh_hash = $4 AND refresh_expires_at > now()
         RETURNING device_id`,
        [...values, digest(body.refresh)],
      );

  if (!result.rowCount) {
    throw new ApiError(401, 'invalid_refresh', 'The refresh token is invalid or expired.');
  }
  return {
    access_token: access,
    refresh_token: refresh,
    token_type: 'Bearer',
    expires_in: accessLifetimeSeconds,
    device_id: result.rows[0].device_id,
  };
}

export async function requireGuestAccess(pool, authorization) {
  const token = /^Bearer ([A-Za-z0-9_-]{43})$/i.exec(authorization ?? '')?.[1];
  if (token) {
    const result = await pool.query(
      `SELECT 1 FROM translator_private.guest_sessions
       WHERE access_hash = $1 AND access_expires_at > now()`,
      [digest(token)],
    );
    if (result.rowCount) return;
  }
  throw new ApiError(401, 'unauthorized', 'A valid device access token is required.');
}
