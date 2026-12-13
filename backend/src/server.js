import { createServer } from 'node:http';
import { pool } from './database.js';
import { guestSession, requireGuestAccess } from './guest-session.js';
import { ApiError, readBody } from './api-error.js';
import { translateOcrBlocks, translateText } from './translation.js';
import { translateDocumentUpload } from './document-translation.js';
import { transcribeSpeech } from './speech.js';
import { saveFeedback } from './feedback.js';
import { lookupWord, saveTranslationReport } from './translation-details.js';

import { syncHistory } from './history.js';

function respond(response, status, body) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  response.end(JSON.stringify(body));
}

const server = createServer(async (request, response) => {
  const path = request.url?.split('?', 1)[0];
  const translation = path === '/api/v1/translations/text/';
  const ocrTranslation = path === '/api/v1/translations/ocr/';
  const documentTranslation = path === '/api/v1/translations/document/';
  const feedback = path === '/api/v1/feedbacks/';
  const report = path === '/api/v1/translations/reports/';
  const dictionary = path === '/api/v1/dictionary/lookup/';
  const history = path === '/api/v1/history/sync/';
  const speech = path === '/api/v1/speech/transcriptions/';
  const notifications = path === '/api/v1/notifications/installations/';
  if (speech || notifications || history || translation || ocrTranslation || documentTranslation || feedback || report || dictionary || path === '/api/v1/auth/token/' || path === '/api/v1/auth/refresh/') {
    if (request.method !== 'POST') {
      response.setHeader('Allow', 'POST');
      respond(response, 405, { error: { type: 'method_not_allowed', message: 'Use POST.' } });
      return;
    }
    try {
      if (speech) {
        await requireGuestAccess(pool, request.headers.authorization);
        respond(response, 200, await transcribeSpeech(request));
      } else if (notifications) {
        await requireGuestAccess(pool, request.headers.authorization);
        const { installation_id, fcm_token } = await readBody(request, 4096);
        if (typeof installation_id !== 'string' ||
            !/^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$/i.test(installation_id) ||
            typeof fcm_token !== 'string' || !/^[A-Za-z0-9_:\-]{16,2048}$/.test(fcm_token)) {
          throw new ApiError(400, 'invalid_installation', 'A valid installation and FCM token are required.');
        }
        await pool.query(
          `insert into translator_private.notification_installations values ($1, $2, now())
           on conflict (installation_id) do update set fcm_token = excluded.fcm_token, refreshed_at = now()`,
          [installation_id, fcm_token],
        );
        respond(response, 200, { data: {} });
      } else if (history) {
        await requireGuestAccess(pool, request.headers.authorization);
        respond(response, 200, await syncHistory(pool, request));
      } else if (translation) {
        await requireGuestAccess(pool, request.headers.authorization);
        respond(response, 200, await translateText(request));
      } else if (ocrTranslation) {
        await requireGuestAccess(pool, request.headers.authorization);
        respond(response, 200, await translateOcrBlocks(request));
      } else if (documentTranslation) {
        await requireGuestAccess(pool, request.headers.authorization);
        const result = await translateDocumentUpload(request);
        response.writeHead(200, {
          'Content-Type': 'application/zip',
          'Content-Disposition': `attachment; filename="${result.fileName}.zip"`,
          'X-Source-Language': result.sourceLanguage,
          'Cache-Control': 'no-store',
        });
        response.end(result.bytes);
      } else if (report || dictionary) {
        await requireGuestAccess(pool, request.headers.authorization);
        if (report) {
          respond(response, 201, await saveTranslationReport(pool, request));
        } else {
          respond(response, 200, await lookupWord(request));
        }
      } else if (feedback) {
        await requireGuestAccess(pool, request.headers.authorization);
        respond(response, 201, await saveFeedback(pool, request));
      } else {
        respond(response, 200, await guestSession(pool, request, path));
      }
    } catch (error) {
      if (error instanceof ApiError) {
        respond(response, error.status, { error: { type: error.type, message: error.message } });
      } else {
        console.error(documentTranslation ? 'Document translation failed.' : 'API database operation failed.');
        const fallbackError = documentTranslation
          ? {
              type: 'document_translation_unavailable',
              message: 'The document could not be translated. Try again.',
            }
          : history
            ? {
                type: 'history_unavailable',
                message: 'History could not be synchronized. Try again.',
              }
            : feedback
              ? {
                  type: 'feedback_unavailable',
                  message: 'Feedback could not be saved. Try again.',
                }
              : {
                  type: 'session_unavailable',
                  message: 'Session service is unavailable.',
                };
        respond(response, 503, { error: fallbackError });
      }
    }
    return;
  }
  if (path !== '/healthz') {
    respond(response, 404, { error: { type: 'not_found', message: 'Endpoint not found.' } });
    return;
  }
  if (request.method !== 'GET') {
    response.setHeader('Allow', 'GET');
    respond(response, 405, { error: { type: 'method_not_allowed', message: 'Use GET.' } });
    return;
  }
  try {
    await pool.query('SELECT 1');
    respond(response, 200, { status: 'ok', database: 'ready' });
  } catch {
    respond(response, 503, { status: 'unavailable', database: 'unreachable' });
  }
});

const host = process.env.BACKEND_HOST ?? '127.0.0.1';
const port = Number(process.env.BACKEND_PORT ?? '8000');
server.listen(port, host, () => {
  console.log(`Translator backend listening on http://${host}:${server.address().port}`);
});

function shutdown() {
  server.close(async () => {
    await pool.end();
  });
}
process.once('SIGINT', shutdown);
process.once('SIGTERM', shutdown);
