import { createHash } from 'node:crypto';
import { ApiError, readBody } from './api-error.js';

const secretPattern = /^[A-Za-z0-9_-]{43}$/;
const idPattern = /^[A-Za-z0-9_-]{1,64}$/;
const uuidPattern = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i;

function validText(value, max) {
  return typeof value === 'string' && value.trim().length > 0 &&
    !value.includes('\x00') && value.length <= max;
}

function validateOperation(operation) {
  if (!operation || !uuidPattern.test(operation.operation_id)) return false;
  if (operation.type === 'clear') return true;
  if (typeof operation.id !== 'string' || !idPattern.test(operation.id)) return false;
  if (operation.type === 'delete') return true;
  if (operation.type === 'pin') return typeof operation.pinned === 'boolean';

  const item = operation.item;
  return operation.type === 'save' && item && item.id === operation.id &&
    validText(item.sourceLanguage, 64) && validText(item.targetLanguage, 64) &&
    validText(item.sourceText, 200000) && validText(item.targetText, 200000) &&
    typeof item.createdAt === 'string' && Number.isFinite(Date.parse(item.createdAt)) &&
    typeof item.isPinned === 'boolean' && (item.onDevice === undefined || typeof item.onDevice === 'boolean');
}

export async function syncHistory(pool, request) {
  const secret = request.headers['x-history-recovery'];
  if (typeof secret !== 'string' || !secretPattern.test(secret)) {
    throw new ApiError(400, 'invalid_recovery', 'A valid history recovery code is required.');
  }
  const { operations = [], restore = false } = await readBody(request, 4 * 1024 * 1024);
  if (!Array.isArray(operations) || operations.length > 3 ||
      !operations.every(validateOperation) || typeof restore !== 'boolean' ||
      (restore && operations.length)) {
    throw new ApiError(400, 'invalid_history', 'The history changes are invalid.');
  }

  const owner = createHash('sha256').update(secret).digest('hex');
  const client = await pool.connect();
  try {
    await client.query('begin');
    if (!restore && operations.length) {
      await client.query(
        'insert into translator_private.history_owners values ($1) on conflict do nothing',
        [owner],
      );
    }
    const ownerResult = await client.query(
      'select 1 from translator_private.history_owners where recovery_hash = $1 for update',
      [owner],
    );
    if (restore && !ownerResult.rowCount) {
      throw new ApiError(404, 'history_not_found', 'No synchronized history matches that recovery code.');
    }
    for (const operation of operations) {
      const receipt = await client.query(
        'insert into translator_private.history_operations values ($1, $2) on conflict do nothing',
        [owner, operation.operation_id],
      );
      if (!receipt.rowCount) continue;
      if (operation.type === 'clear') {
        await client.query(
          'update translator_private.translation_history set item = null where recovery_hash = $1 and item is not null',
          [owner],
        );
      } else if (operation.type === 'pin') {
        await client.query(
          `update translator_private.translation_history
           set item = jsonb_set(item, '{isPinned}', to_jsonb($3::boolean))
           where recovery_hash = $1 and item_id = $2 and item is not null`,
          [owner, operation.id, operation.pinned],
        );
      } else if (operation.type === 'delete') {
        await client.query(
          `insert into translator_private.translation_history (recovery_hash, item_id)
           values ($1, $2) on conflict (recovery_hash, item_id) do update set item = null`,
          [owner, operation.id],
        );
      } else {
        const { id, sourceLanguage, targetLanguage, sourceText, targetText, createdAt, isPinned, onDevice } = operation.item;
        await client.query(
          `insert into translator_private.translation_history (recovery_hash, item_id, item, created_at)
           values ($1, $2, $3, $4) on conflict (recovery_hash, item_id) do nothing`,
          [owner, id, { id, sourceLanguage, targetLanguage, sourceText, targetText, createdAt, isPinned, onDevice },
            new Date(createdAt).toISOString()],
        );
      }
    }
    const result = operations.length ? { rows: [] } : await client.query(
      `select item from translator_private.translation_history
       where recovery_hash = $1 and item is not null
       order by created_at desc, item_id desc limit 200`,
      [owner],
    );
    await client.query('commit');
    return { items: result.rows.map(({ item }) => item) };
  } catch (error) {
    await client.query('rollback');
    throw error;
  } finally {
    client.release();
  }
}
