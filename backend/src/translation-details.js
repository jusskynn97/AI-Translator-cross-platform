import { createHash } from 'node:crypto';
import { convert } from 'html-to-text';
import { ApiError, readBody } from './api-error.js';

const issues = new Set([
  'incorrectTranslation', 'incompleteTranslation', 'wrongLanguageDetected',
  'grammarOrWordingIssue', 'audioAndTextDoNotMatch', 'offensiveOrUnsafeContent', 'other',
]);
const languageCode = /^[a-z]{2,3}(?:-[a-z]{2,4})?$/i;

export async function saveTranslationReport(pool, request) {
  const body = await readBody(request, 196608);
  const { request_id, original_text, translated_text, source_language, target_language, issue, details = '' } = body;
  const hasText = (value, limit) =>
    typeof value === 'string' && value.trim() && value.length <= limit && !value.includes('\x00');
  if (
    typeof request_id !== 'string' || !/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i.test(request_id) ||
    !hasText(original_text, 5000) || !hasText(translated_text, 20000) ||
    typeof source_language !== 'string' || !languageCode.test(source_language) ||
    typeof target_language !== 'string' || !languageCode.test(target_language) ||
    !issues.has(issue) || typeof details !== 'string' || details.length > 2000 || details.includes('\x00')
  ) {
    throw new ApiError(400, 'invalid_translation_report', 'The translation report is incomplete or invalid.');
  }
  const fields = [request_id, original_text, translated_text, source_language, target_language, issue, details.trim()];
  const id = createHash('sha256').update(JSON.stringify(fields)).digest('hex').slice(0, 32);
  const { rows } = await pool.query(
    `INSERT INTO translator_private.translation_reports
     (id, request_id, original_text, translated_text, source_language, target_language, issue, details)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
     ON CONFLICT (id) DO UPDATE SET id = EXCLUDED.id
     RETURNING id`,
    [id, ...fields],
  );
  return { data: { id: rows[0].id } };
}

export async function lookupWord(request, fetchImpl = fetch) {
  const { word, language } = await readBody(request, 1024);
  if (
    typeof word !== 'string' || !/^\p{L}[\p{L}\p{M}'’\-]{0,79}$/u.test(word) ||
    typeof language !== 'string' || !languageCode.test(language)
  ) {
    throw new ApiError(400, 'invalid_word', 'Enter one word and a valid source language.');
  }
  const term = word.normalize('NFC');
  const code = { 'zh-TW': 'zh', fil: 'tl' }[language] ?? language;
  const article = 'https://en.wiktionary.org/wiki/' + encodeURIComponent(term);
  let entries;
  try {
    const result = await fetchImpl('https://en.wiktionary.org/api/rest_v1/page/definition/' + encodeURIComponent(term), {
      headers: { 'User-Agent': 'TranslatorCourseProject/0.1 (dictionary lookup)', Accept: 'application/json' },
      redirect: 'error',
      signal: AbortSignal.timeout(6000),
    });
    if (result.status === 404) {
      entries = [];
    } else {
      if (!result.ok) throw new Error('Wiktionary request failed');
      entries = (await result.json())[code] ?? [];
    }
  } catch {
    throw new ApiError(502, 'dictionary_unavailable', 'The dictionary is temporarily unavailable.');
  }

  const definitions = [];
  const examples = [];
  const plainText = (html) => typeof html === 'string'
    ? convert(html, { wordwrap: false, selectors: [{ selector: 'a', options: { ignoreHref: true } }] }).trim()
    : '';
  for (const entry of entries) {
    for (const sense of entry.definitions ?? []) {
      const definition = plainText(sense.definition);
      if (definition && definitions.length < 3) definitions.push(definition);
      for (const example of sense.examples ?? []) {
        const text = plainText(example);
        if (text && examples.length < 2) examples.push(text);
      }
    }
  }

  return { data: { definitions, examples, source_url: article } };
}
