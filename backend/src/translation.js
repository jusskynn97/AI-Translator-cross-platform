import { randomUUID } from 'node:crypto';
import { detectAll } from 'tinyld';
import OpenCC from 'opencc-js';
import { ApiError, readBody } from './api-error.js';

// Model language codes from Meta's M2M100 model card.
const modelLanguages = new Set((
  'af am ar ast az ba be bg bn br bs ca ceb cs cy da de el en es et fa ff fi fr fy ga gd gl gu ' +
  'ha he hi hr ht hu hy id ig ilo is it ja jv ka kk km kn ko lb lg ln lo lt lv mg mk ml mn mr ' +
  'ms my ne nl no ns oc or pa pl ps pt ro ru sd si sk sl so sq sr ss su sv sw ta th tl tn tr ' +
  'uk ur uz vi wo xh yi yo zh zu'
).split(' '));
const maxOcrBlocks = 50;
const ocrTranslationConcurrency = 3;
const documentTranslationConcurrency = 3;
const maxDocumentTranslationChunkLength = 4500;
const maxParagraphsPerDocumentBatch = 25;
const documentParagraphBoundary = '[[[DOC_PARAGRAPH_BOUNDARY]]]';
const toModelCode = (code) => ({ fil: 'tl', 'zh-TW': 'zh' }[code] ?? code);
const simplify = OpenCC.Converter({ from: 'tw', to: 'cn' });
const toTraditional = OpenCC.Converter({ from: 'cn', to: 'tw' });

function detectSource(text) {
  const sample = text.normalize('NFC').match(/\p{L}[\p{L}\p{M}]*/gu)?.join(' ') ?? '';
  // Vietnamese-only letter/tone combinations remain informative in short words.
  if (/[ăơưấầẩẫậắằẳẵặếềểễệốồổỗộớờởỡợứừửữự]/iu.test(sample)) return 'vi';
  const [best, second] = sample.length >= 4 ? detectAll(sample) : [];
  if (!best || best.accuracy < 0.35 || best.accuracy - (second?.accuracy ?? 0) < 0.08) {
    throw new ApiError(422, 'language_undetected', 'Choose the source language manually.');
  }
  return best.lang === 'zh' && simplify(text) !== text ? 'zh-TW' : best.lang;
}

async function translateWithCloudflare(text, source, target, fetchImpl) {
  const account = process.env.CLOUDFLARE_ACCOUNT_ID;
  const token = process.env.CLOUDFLARE_API_TOKEN;
  if (process.env.TRANSLATION_PROVIDER !== 'cloudflare' || !/^[a-f0-9]{32}$/i.test(account ?? '') || !token) {
    throw new ApiError(503, 'translation_unavailable', 'Cloudflare translation is not configured.');
  }

  let response;
  let payload;
  try {
    response = await fetchImpl(
      `https://api.cloudflare.com/client/v4/accounts/${account}/ai/run/@cf/meta/m2m100-1.2b`,
      {
        method: 'POST',
        headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ text, source_lang: source, target_lang: target }),
        redirect: 'error',
        signal: AbortSignal.timeout(10000),
      },
    );
    payload = await response.json().catch(() => null);
  } catch (error) {
    if (error.name === 'TimeoutError') {
      throw new ApiError(504, 'translation_timeout', 'The translation service timed out.');
    }
    throw new ApiError(502, 'translation_failed', 'Cannot reach the translation service.');
  }

  if (response.status === 429) {
    const quota = payload?.errors?.some(({ code }) => code === 3036);
    throw new ApiError(429, quota ? 'translation_quota' : 'translation_busy',
      quota ? 'Cloudflare free translation quota is exhausted.' : 'The translation service is busy. Try again.');
  }
  const translated = payload?.result?.translated_text;
  if (!response.ok || !payload?.success || typeof translated !== 'string' || !translated.trim()) {
    throw new ApiError(502, 'translation_failed', 'The translation service could not complete the request.');
  }
  return translated;
}

function validateLanguages(source, target) {
  if (typeof source !== 'string' || typeof target !== 'string') {
    throw new ApiError(422, 'unsupported_language', 'The selected language is unavailable online.');
  }
}

async function translateTextValue(text, source, target, fetchImpl) {
  const detected = source === 'auto' ? detectSource(text) : source;
  const from = toModelCode(detected);
  const to = toModelCode(target);
  if (!modelLanguages.has(from) || !modelLanguages.has(to)) {
    throw new ApiError(422, 'unsupported_language', 'The selected language is unavailable online.');
  }

  const normalized = detected === 'zh-TW' ? simplify(text) : text;
  const translated = detected === target || from === to
    ? normalized
    : await translateWithCloudflare(normalized, from, to, fetchImpl);
  return {
    source_language: detected,
    translated_text: detected === target ? text : target === 'zh-TW' ? toTraditional(translated) : translated,
  };
}

function splitDocumentParagraph(text) {
  const chunks = [];
  let remaining = text.trim();
  while (remaining.length > maxDocumentTranslationChunkLength) {
    let boundary = remaining.lastIndexOf(' ', maxDocumentTranslationChunkLength);
    if (boundary < maxDocumentTranslationChunkLength / 2) {
      boundary = maxDocumentTranslationChunkLength;
    }
    if (
      remaining.charCodeAt(boundary - 1) >= 0xd800 &&
      remaining.charCodeAt(boundary - 1) <= 0xdbff
    ) {
      boundary--;
    }
    chunks.push(remaining.slice(0, boundary));
    remaining = remaining.slice(boundary).trimStart();
  }
  if (remaining) chunks.push(remaining);
  return chunks;
}

function makeDocumentTranslationBatches(paragraphs) {
  const batches = [];
  let current = [];
  let currentLength = 0;
  const flush = () => {
    if (current.length) batches.push(current);
    current = [];
    currentLength = 0;
  };

  for (let index = 0; index < paragraphs.length; index++) {
    const text = paragraphs[index].replace(/\s+/gu, ' ').trim();
    if (!text) continue;
    if (text.length > maxDocumentTranslationChunkLength) {
      flush();
      batches.push([{ index, text }]);
      continue;
    }
    const separatorLength = current.length ? 1 : 0;
    if (
      current.length &&
      (currentLength + separatorLength + text.length >
        maxDocumentTranslationChunkLength ||
        current.length >= maxParagraphsPerDocumentBatch)
    ) {
      flush();
    }
    currentLength += (current.length ? 1 : 0) + text.length;
    current.push({ index, text });
  }
  flush();
  return batches;
}

async function translateDocumentParagraph(text, source, target, fetchImpl) {
  const translatedChunks = [];
  for (const chunk of splitDocumentParagraph(text)) {
    const result = await translateTextValue(chunk, source, target, fetchImpl);
    translatedChunks.push(result.translated_text);
  }
  const chunkSeparator = ['ja', 'th', 'zh', 'zh-TW'].includes(target) ? '' : ' ';
  return translatedChunks.join(chunkSeparator);
}

export async function translateDocumentParagraphs(
  paragraphs,
  source = 'auto',
  target,
  fetchImpl = fetch,
) {
  validateLanguages(source, target);
  if (
    !Array.isArray(paragraphs) ||
    paragraphs.length === 0 ||
    paragraphs.some((paragraph) => typeof paragraph !== 'string')
  ) {
    throw new ApiError(400, 'invalid_document', 'The document contains no translatable text.');
  }

  const sourceText = paragraphs.join('\n');
  if (!sourceText.trim() || sourceText.length > 50000) {
    throw new ApiError(400, 'invalid_document', 'Provide 1 to 50000 characters to translate.');
  }
  const detected = source === 'auto' ? detectSource(sourceText) : source;
  const translatedParagraphs = paragraphs.map((paragraph) =>
    paragraph.trim() ? undefined : '',
  );
  const batches = makeDocumentTranslationBatches(paragraphs);
  let nextIndex = 0;
  let hasFailed = false;
  let firstFailure;
  const workers = Array.from(
    { length: Math.min(documentTranslationConcurrency, batches.length) },
    async () => {
      while (!hasFailed && nextIndex < batches.length) {
        const index = nextIndex++;
        const batch = batches[index];
        try {
          if (batch.length === 1) {
            const { index: paragraphIndex, text } = batch[0];
            translatedParagraphs[paragraphIndex] = await translateDocumentParagraph(
              text,
              detected,
              target,
              fetchImpl,
            );
            continue;
          }

          const batchText = batch
            .map(({ text }) => text)
            .join(`\n${documentParagraphBoundary}\n`);
          const result = await translateTextValue(
            batchText,
            detected,
            target,
            fetchImpl,
          );
          const translatedParts = result.translated_text
            .split(documentParagraphBoundary)
            .map((part) => part.trim());
          if (
            translatedParts.length === batch.length &&
            translatedParts.every((part) => part.trim())
          ) {
            batch.forEach(({ index: paragraphIndex }, partIndex) => {
              translatedParagraphs[paragraphIndex] = translatedParts[partIndex].trim();
            });
          } else {
            const translations = [];
            for (const { text } of batch) {
              translations.push(
                await translateDocumentParagraph(text, detected, target, fetchImpl),
              );
            }
            batch.forEach(({ index: paragraphIndex }, partIndex) => {
              translatedParagraphs[paragraphIndex] = translations[partIndex];
            });
          }
        } catch (error) {
          if (!hasFailed) {
            hasFailed = true;
            firstFailure = error;
          }
        }
      }
    },
  );
  await Promise.all(workers);
  if (hasFailed) throw firstFailure;

  return {
    source_language: detected,
    translated_paragraphs: translatedParagraphs,
  };
}

export async function translateText(request, fetchImpl = fetch) {
  const { text, source_language: source = 'auto', target_language: target } = await readBody(request, 32768);
  if (typeof text !== 'string' || !text.trim() || text.length > 5000) {
    throw new ApiError(400, 'invalid_text', 'Provide 1 to 5000 characters to translate.');
  }

  validateLanguages(source, target);
  const result = await translateTextValue(text, source, target, fetchImpl);
  return {
    request_id: randomUUID(),
    source_language: result.source_language,
    target_language: target,
    translated_text: result.translated_text,
    cached: false,
  };
}

export async function translateOcrBlocks(request, fetchImpl = fetch) {
  const {
    blocks,
    source_language: source = 'auto',
    target_language: target,
  } = await readBody(request, 512 * 1024);

  validateLanguages(source, target);
  if (!Array.isArray(blocks) || blocks.length === 0 || blocks.length > maxOcrBlocks) {
    throw new ApiError(400, 'invalid_ocr_blocks', `Provide 1 to ${maxOcrBlocks} OCR blocks.`);
  }

  const ids = new Set();
  for (const block of blocks) {
    if (
      !block ||
      typeof block.id !== 'string' ||
      !block.id.trim() ||
      ids.has(block.id) ||
      typeof block.text !== 'string' ||
      !block.text.trim() ||
      block.text.length > 5000 ||
      !block.bbox ||
      typeof block.bbox !== 'object' ||
      Array.isArray(block.bbox)
    ) {
      throw new ApiError(400, 'invalid_ocr_blocks', 'Each OCR block needs a unique id, text, and bounding box.');
    }
    ids.add(block.id);
  }

  const combinedText = blocks.map(({ text }) => text).join(' ');
  const detected = source === 'auto' ? detectSource(combinedText) : source;
  const translatedBlocks = new Array(blocks.length);
  let nextIndex = 0;
  let hasFailed = false;
  let firstFailure;
  const workerCount = Math.min(ocrTranslationConcurrency, blocks.length);
  const workers = Array.from({ length: workerCount }, async () => {
    while (!hasFailed && nextIndex < blocks.length) {
      const index = nextIndex++;
      const block = blocks[index];
      try {
        const result = await translateTextValue(block.text, detected, target, fetchImpl);
        translatedBlocks[index] = {
          id: block.id,
          source_text: block.text,
          translated_text: result.translated_text,
          bbox: block.bbox,
        };
      } catch (error) {
        if (!hasFailed) {
          hasFailed = true;
          firstFailure = error;
        }
      }
    }
  });
  await Promise.all(workers);
  if (hasFailed) throw firstFailure;

  return {
    request_id: randomUUID(),
    source_language: detected,
    target_language: target,
    provider: 'cloudflare',
    blocks: translatedBlocks,
  };
}
