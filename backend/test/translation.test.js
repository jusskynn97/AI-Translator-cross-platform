import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { Readable } from 'node:stream';
import test from 'node:test';
import { translateOcrBlocks, translateText } from '../src/translation.js';

process.env.TRANSLATION_PROVIDER = 'cloudflare';
process.env.CLOUDFLARE_ACCOUNT_ID = '0'.repeat(32);
process.env.CLOUDFLARE_API_TOKEN = 'test-only';

const request = (payload) => Readable.from([Buffer.from(JSON.stringify(payload))]);

test('detects the source locally and returns the Flutter response shape', async () => {
  const result = await translateText(
    request({
      text: 'Ngày mai chúng ta sẽ đi xem phim.',
      source_language: 'auto',
      target_language: 'en',
    }),
    async (_url, options) => {
      const body = JSON.parse(options.body);
      assert.equal(body.source_lang, 'vi');
      assert.equal(body.target_lang, 'en');
      return Response.json({ success: true, result: { translated_text: 'Tomorrow we will go to the movies.' } });
    },
  );
  assert.match(result.request_id, /^[0-9a-f-]{36}$/);
  assert.deepEqual(result, {
    request_id: result.request_id,
    source_language: 'vi',
    target_language: 'en',
    translated_text: 'Tomorrow we will go to the movies.',
    cached: false,
  });
});

test('recognizes every Flutter language code for manual selection', async () => {
  const catalog = readFileSync(new URL(
    '../../language-translator/lib/utility/enumeration/translation_language.dart',
    import.meta.url,
  ), 'utf8');
  const codes = [...catalog.matchAll(/^\s+\w+\('([^']+)',/gm)].map((match) => match[1]);
  assert.ok(codes.length > 90);
  for (const code of codes) {
    const result = await translateText(request({
      text: 'Test input',
      source_language: code,
      target_language: code,
    }), () => assert.fail('Same-language requests should not consume Cloudflare quota'));
    assert.equal(result.source_language, code);
    assert.equal(result.target_language, code);
  }
});

test('converts the provider Chinese result to Traditional Chinese', async () => {
  const result = await translateText(request({
    text: 'Chinese language',
    source_language: 'en',
    target_language: 'zh-TW',
  }), async (_url, options) => {
    assert.equal(JSON.parse(options.body).target_lang, 'zh');
    return Response.json({ success: true, result: { translated_text: '汉语' } });
  });
  assert.equal(result.translated_text, '漢語');
});

test('reports Free quota exhaustion without using another provider', async () => {
  await assert.rejects(translateText(request({
    text: 'Good morning.',
    source_language: 'en',
    target_language: 'vi',
  }), async () => Response.json({ errors: [{ code: 3036 }] }, { status: 429 })),
  { status: 429, type: 'translation_quota' });
});

test('translates OCR blocks in one batch while preserving order and bounding concurrency', async () => {
  let activeRequests = 0;
  let maxActiveRequests = 0;
  const blocks = Array.from({ length: 8 }, (_, index) => ({
    id: `block-${index}`,
    text: `Ngày mai chúng ta đi xem phim số ${index}.`,
    bbox: { left: index, top: 0, right: index + 10, bottom: 10 },
  }));
  const result = await translateOcrBlocks(request({
    blocks,
    source_language: 'auto',
    target_language: 'en',
  }), async (_url, options) => {
    activeRequests++;
    maxActiveRequests = Math.max(maxActiveRequests, activeRequests);
    await new Promise((resolve) => setTimeout(resolve, 10));
    activeRequests--;
    const body = JSON.parse(options.body);
    assert.equal(body.source_lang, 'vi');
    return Response.json({
      success: true,
      result: { translated_text: `translated: ${body.text}` },
    });
  });

  assert.equal(result.source_language, 'vi');
  assert.equal(result.blocks.length, blocks.length);
  assert.ok(maxActiveRequests > 1);
  assert.ok(maxActiveRequests <= 3);
  assert.deepEqual(result.blocks.map(({ id }) => id), blocks.map(({ id }) => id));
  assert.deepEqual(result.blocks[0].bbox, blocks[0].bbox);
  assert.equal(result.blocks[0].translated_text, `translated: ${blocks[0].text}`);
});

test('rejects invalid OCR blocks before calling the translation provider', async () => {
  await assert.rejects(translateOcrBlocks(request({
    blocks: [{ id: 'same', text: 'Hello', bbox: {} }, { id: 'same', text: 'World', bbox: {} }],
    source_language: 'en',
    target_language: 'vi',
  }), () => assert.fail('Invalid OCR batches must not call the provider')),
  { status: 400, type: 'invalid_ocr_blocks' });
});
