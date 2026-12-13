import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { once } from 'node:events';
import test from 'node:test';
import { pool } from '../src/database.js';

test('report persists once and Wiktionary returns real word data', { timeout: 30000 }, async () => {
  const device = 'details-test-' + randomUUID();
  const requestId = randomUUID();
  const server = spawn(process.execPath, ['src/server.js'], {
    env: { ...process.env, BACKEND_HOST: '127.0.0.1', BACKEND_PORT: '0' },
  });
  try {
    const [message] = await Promise.race([
      once(server.stdout, 'data'),
      once(server, 'exit').then(() => { throw new Error('Backend exited early'); }),
    ]);
    const base = message.toString().match(/http:\/\/127\.0\.0\.1:\d+/)?.[0];
    assert.ok(base);
    async function post(path, data, token) {
      const response = await fetch(base + '/api/v1/' + path, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ...(token && { Authorization: 'Bearer ' + token }) },
        body: JSON.stringify(data),
        signal: AbortSignal.timeout(8000),
      });
      return { status: response.status, data: await response.json() };
    }

    const issued = await post('auth/token/', { device_id: device, platform: 'ANDROID' });
    assert.equal(issued.status, 200);
    const token = issued.data.access_token;
    const report = {
      request_id: requestId, original_text: 'Good morning.',
      translated_text: 'Chào buổi sáng.', source_language: 'en', target_language: 'vi',
      issue: 'grammarOrWordingIssue', details: 'Integration check',
    };
    assert.equal((await post('translations/reports/', report)).status, 401);
    assert.equal((await post('translations/reports/', { ...report, issue: 'invalid' }, token)).status, 400);
    const sent = await post('translations/reports/', report, token);
    assert.equal(sent.status, 201);
    assert.deepEqual(await post('translations/reports/', report, token), sent);
    const { rows } = await pool.query(
      'SELECT original_text, translated_text, issue, details FROM translator_private.translation_reports WHERE request_id=$1',
      [requestId],
    );
    assert.deepEqual(rows, [{
      original_text: report.original_text, translated_text: report.translated_text,
      issue: report.issue, details: report.details,
    }]);

    const en = await post('dictionary/lookup/', { word: 'book', language: 'en' }, token);
    assert.equal(en.status, 200);
    assert.ok(en.data.data.definitions.length && en.data.data.examples.length);
    assert.match(en.data.data.source_url, /en\.wiktionary\.org\/wiki\/book$/);
    const vi = await post('dictionary/lookup/', { word: 'sách', language: 'vi' }, token);
    assert.equal(vi.status, 200);
    assert.ok(vi.data.data.definitions.length);
    const absent = await post('dictionary/lookup/', { word: 'zzzzqwxzabcdz', language: 'en' }, token);
    assert.equal(absent.status, 200);
    assert.deepEqual(absent.data.data.definitions, []);
  } finally {
    server.kill();
    try {
      await pool.query('DELETE FROM translator_private.translation_reports WHERE request_id=$1', [requestId]);
      await pool.query('DELETE FROM translator_private.guest_sessions WHERE device_id=$1', [device]);
    } finally {
      await pool.end();
    }
  }
});
