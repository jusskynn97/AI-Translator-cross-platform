import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { createHash, randomUUID } from 'node:crypto';
import { once } from 'node:events';
import test from 'node:test';
import { pool } from '../src/database.js';

test('guest session HTTP contract on Supabase', { timeout: 30000 }, async () => {
  const device = `contract-test-${randomUUID()}`;
  const child = spawn(process.execPath, ['src/server.js'], {
    env: { ...process.env, BACKEND_HOST: '127.0.0.1', BACKEND_PORT: '0' },
  });
  try {
    const [message] = await Promise.race([
      once(child.stdout, 'data'),
      once(child, 'exit').then(() => { throw new Error('Backend exited early'); }),
    ]);
    const origin = message.toString().match(/http:\/\/127\.0\.0\.1:\d+/)?.[0];
    assert.ok(origin);
    async function request(path, body) {
      const response = await fetch(`${origin}/api/v1/auth/${path}/`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(8000),
      });
      return { status: response.status, body: await response.json() };
    }

    assert.equal((await request('token', { platform: 'ANDROID' })).status, 400);
    assert.equal((await request('refresh', {})).status, 400);
    const issued = await request('token', { device_id: device, platform: 'ANDROID' });
    assert.equal(issued.status, 200);
    assert.equal(issued.body.device_id, device);
    assert.equal(issued.body.token_type, 'Bearer');
    assert.equal(issued.body.expires_in, 900);
    assert.match(issued.body.access_token, /^[\w-]{43}$/);
    assert.match(issued.body.refresh_token, /^[\w-]{43}$/);

    const attempts = await Promise.all([
      request('refresh', { refresh: issued.body.refresh_token }),
      request('refresh', { refresh: issued.body.refresh_token }),
    ]);
    assert.deepEqual(attempts.map(({ status }) => status).sort(), [200, 401]);
    const active = attempts.find(({ status }) => status === 200).body;
    assert.equal(active.device_id, device);
    assert.notEqual(active.access_token, issued.body.access_token);
    assert.notEqual(active.refresh_token, issued.body.refresh_token);

    const digest = (value) => createHash('sha256').update(value).digest('hex');
    const { rows } = await pool.query(
      'SELECT access_hash, refresh_hash FROM translator_private.guest_sessions WHERE device_id = $1',
      [device],
    );
    assert.deepEqual(rows, [{
      access_hash: digest(active.access_token),
      refresh_hash: digest(active.refresh_token),
    }]);
    await pool.query(
      'UPDATE translator_private.guest_sessions SET refresh_expires_at = now() WHERE device_id = $1',
      [device],
    );
    assert.equal((await request('refresh', { refresh: active.refresh_token })).status, 401);
  } finally {
    child.kill();
    try {
      await pool.query('DELETE FROM translator_private.guest_sessions WHERE device_id = $1', [device]);
    } finally {
      await pool.end();
    }
  }
});
