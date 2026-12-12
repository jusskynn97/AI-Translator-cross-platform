import assert from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';
import test from 'node:test';
import { pool } from '../src/database.js';

const origin = process.env.TEST_BACKEND_URL ?? 'http://127.0.0.1:8001';

test('Feedback persists optional email and deduplicates retries on Supabase', async () => {
  const marker = `feedback-test-${randomUUID()}`;
  const id = randomBytes(16).toString('hex');
  async function post(path, body, headers = {}) {
    const response = await fetch(`${origin}/api/v1/${path}/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...headers },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(7000),
    });
    return { status: response.status, body: await response.json() };
  }

  try {
    const session = await post('auth/token', { device_id: marker, platform: 'ANDROID' });
    assert.equal(session.status, 200);
    const authorization = { Authorization: `Bearer ${session.body.access_token}` };
    assert.equal((await post('feedbacks', { content: marker })).status, 401);
    assert.equal((await post('feedbacks', { content: ' ', email: '' }, authorization)).status, 400);
    assert.equal((await post('feedbacks', { content: marker, email: 'bad' }, authorization)).status, 400);

    const headers = { ...authorization, 'Idempotency-Key': id };
    const withEmail = { content: marker, email: 'feedback@example.com' };
    const [sent, duplicate] = await Promise.all([
      post('feedbacks', withEmail, headers),
      post('feedbacks', withEmail, headers),
    ]);
    assert.equal(sent.status, 201);
    assert.deepEqual(duplicate, sent);
    assert.equal((await post('feedbacks', { ...withEmail, email: '' }, headers)).status, 409);
    assert.equal((await post('feedbacks', { content: `${marker}-blank`, email: '' }, authorization)).status, 201);
    assert.equal((await post('feedbacks', { content: `${marker}-absent` }, authorization)).status, 201);

    const { rows } = await pool.query(
      'SELECT content, email FROM translator_private.feedback WHERE content IN ($1, $2, $3) ORDER BY content',
      [marker, `${marker}-blank`, `${marker}-absent`],
    );
    assert.deepEqual(rows, [
      { content: marker, email: 'feedback@example.com' },
      { content: `${marker}-absent`, email: null },
      { content: `${marker}-blank`, email: null },
    ]);
  } finally {
    try {
      await pool.query(
        'DELETE FROM translator_private.feedback WHERE content IN ($1, $2, $3)',
        [marker, `${marker}-blank`, `${marker}-absent`],
      );
      await pool.query('DELETE FROM translator_private.guest_sessions WHERE device_id = $1', [marker]);
    } finally {
      await pool.end();
    }
  }
});
