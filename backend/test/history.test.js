import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { once } from 'node:events';
import test from 'node:test';
import { pool } from '../src/database.js';

test('history sync survives reissue, isolates other guests and never replays a clear', { timeout: 25000 }, async () => {
  const deviceId = 'history-test-' + randomUUID();
  const recovery = randomBytes(32).toString('base64url');
  const hash = createHash('sha256').update(recovery).digest('hex');
  const installationId = randomUUID();
  const server = spawn(process.execPath, ['src/server.js'], {
    env: { ...process.env, BACKEND_HOST: '127.0.0.1', BACKEND_PORT: '0' },
  });
  try {
    const [output] = await Promise.race([
      once(server.stdout, 'data'),
      once(server, 'exit').then(() => { throw new Error('Backend exited early'); }),
    ]);
    const base = output.toString().match(/http:\/\/127\.0\.0\.1:\d+/)?.[0];
    assert.ok(base);
    async function post(path, body, token, secret) {
      const response = await fetch(base + '/api/v1/' + path, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(token && { Authorization: 'Bearer ' + token }),
          ...(secret && { 'X-History-Recovery': secret }),
        },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(8000),
      });
      return { status: response.status, data: await response.json() };
    }

    const issue = () => post('auth/token/', { device_id: deviceId, platform: 'ANDROID' });
    const first = (await issue()).data.access_token;
    const second = (await issue()).data.access_token;
    const sync = (operations = [], token = first, secret = recovery, restore = false) =>
      post('history/sync/', { operations, restore }, token, secret);
    assert.equal((await sync([], '')).status, 401);
    const item = {
      id: randomUUID(), sourceLanguage: 'en', targetLanguage: 'vi',
      sourceText: 'A book', targetText: 'Một cuốn sách', isPinned: false,
      createdAt: new Date().toISOString(),
    };
    const op = (type, data = {}) => ({ operation_id: randomUUID(), type, ...data });
    const save = op('save', { id: item.id, item });
    assert.equal((await sync([save])).status, 200);
    assert.equal((await sync([save])).status, 200);
    assert.deepEqual((await sync([], second, recovery, true)).data.items, [item]);
    assert.deepEqual((await sync([], second, randomBytes(32).toString('base64url'))).data.items, []);
    assert.equal((await sync([], second, randomBytes(32).toString('base64url'), true)).status, 404);
    assert.equal((await sync([op('pin', { id: item.id, pinned: true })])).status, 200);
    assert.equal((await sync()).data.items[0].isPinned, true);
    assert.equal((await sync([op('delete', { id: item.id })])).status, 200);
    assert.equal((await sync([save])).status, 200);
    assert.deepEqual((await sync()).data.items, []);

    const clear = op('clear');
    assert.equal((await sync([clear])).status, 200);
    const next = { ...item, id: randomUUID() };
    assert.equal((await sync([op('save', { id: next.id, item: next })])).status, 200);
    assert.equal((await sync([clear])).status, 200);
    assert.deepEqual((await sync()).data.items, [next]);

    async function install(suffix) {
      return post('notifications/installations/', {
        installation_id: installationId, fcm_token: 'test_installation_' + suffix,
      }, first);
    }
    assert.equal((await install('original')).status, 200);
    assert.equal((await install('refreshed')).status, 200);
    const { rows } = await pool.query(
      'select fcm_token from translator_private.notification_installations where installation_id = $1',
      [installationId],
    );
    assert.deepEqual(rows, [{ fcm_token: 'test_installation_refreshed' }]);
  } finally {
    server.kill();
    try {
      await pool.query('delete from translator_private.notification_installations where installation_id = $1', [installationId]);
      await pool.query('delete from translator_private.history_operations where recovery_hash = $1', [hash]);
      await pool.query('delete from translator_private.translation_history where recovery_hash = $1', [hash]);
      await pool.query('delete from translator_private.history_owners where recovery_hash = $1', [hash]);
      await pool.query('delete from translator_private.guest_sessions where device_id = $1', [deviceId]);
    } finally {
      await pool.end();
    }
  }
});
