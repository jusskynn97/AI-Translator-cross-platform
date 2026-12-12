import { randomUUID } from 'node:crypto';
import { ApiError, readBody } from './api-error.js';

export async function saveFeedback(pool, request) {
  const { content, email = '' } = await readBody(request, 64 * 1024);
  if (
    typeof content !== 'string' || !content.trim() ||
    content.trim().length > 10000 || content.includes('\x00')
  ) {
    throw new ApiError(400, 'invalid_feedback', 'Enter feedback up to 10000 characters.');
  }
  if (
    typeof email !== 'string' || email.trim().length > 254 ||
    (email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim()))
  ) {
    throw new ApiError(400, 'invalid_email', 'Enter a valid email or leave it blank.');
  }
  const id = request.headers['idempotency-key'];
  if (id !== undefined && !/^[a-f0-9]{32}$/i.test(id)) {
    throw new ApiError(400, 'invalid_feedback_key', 'The feedback submission key is invalid.');
  }

  const { rows } = await pool.query(
    `INSERT INTO translator_private.feedback (id, content, email)
     VALUES ($1, $2, $3)
     ON CONFLICT (id) DO UPDATE SET id = EXCLUDED.id
       WHERE feedback.content = EXCLUDED.content
         AND feedback.email IS NOT DISTINCT FROM EXCLUDED.email
     RETURNING id`,
    [id ?? randomUUID(), content.trim(), email.trim() || null],
  );
  if (!rows.length) {
    throw new ApiError(409, 'feedback_key_conflict', 'This submission key already belongs to another response.');
  }
  return { data: { id: rows[0].id } };
}
