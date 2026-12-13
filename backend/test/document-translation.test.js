import assert from 'node:assert/strict';
import { Readable } from 'node:stream';
import test from 'node:test';
import JSZip from 'jszip';
import { DOMParser } from '@xmldom/xmldom';
import { PDFDocument, StandardFonts, rgb } from 'pdf-lib';
import * as pdfjs from 'pdfjs-dist/legacy/build/pdf.mjs';
import { translateDocumentBuffer, translateDocumentUpload } from '../src/document-translation.js';
import { translateDocumentParagraphs } from '../src/translation.js';

process.env.TRANSLATION_PROVIDER = 'cloudflare';
process.env.CLOUDFLARE_ACCOUNT_ID = '0'.repeat(32);
process.env.CLOUDFLARE_API_TOKEN = 'test-only';

const wordNamespace = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
const mockTranslator = async (_url, options) => {
  const { text, source_lang: source, target_lang: target } = JSON.parse(options.body);
  assert.equal(source, 'en');
  assert.equal(target, 'vi');
  return Response.json({
    success: true,
    result: { translated_text: text === 'Hello world' ? 'Xin chào mọi người' : `Dịch: ${text}` },
  });
};

async function createDocx() {
  const archive = new JSZip();
  archive.file(
    'word/document.xml',
    `<w:document xmlns:w="${wordNamespace}"><w:body><w:p><w:r><w:t xml:space="preserve">Hello </w:t></w:r><w:r><w:rPr><w:b/></w:rPr><w:t>world</w:t></w:r></w:p></w:body></w:document>`,
  );
  archive.file('word/media/picture.png', Buffer.from([1, 2, 3, 4]));
  return archive.generateAsync({ type: 'nodebuffer' });
}

async function unpackTranslation(result) {
  const bundle = await JSZip.loadAsync(result.bytes);
  const document = bundle.file(result.fileName);
  const metadata = bundle.file('translation.json');
  assert.ok(document);
  assert.ok(metadata);
  return {
    document: await document.async('nodebuffer'),
    metadata: JSON.parse(await metadata.async('text')),
  };
}

test('translates DOCX text while retaining its original media and metadata', async () => {
  const sourceBytes = await createDocx();
  const result = await translateDocumentBuffer(
    {
      file: { name: 'sample.docx', bytes: sourceBytes },
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    },
    mockTranslator,
  );
  const { document, metadata } = await unpackTranslation(result);
  const translatedDocx = await JSZip.loadAsync(document);
  const xml = await translatedDocx.file('word/document.xml').async('text');
  const image = await translatedDocx.file('word/media/picture.png').async('nodebuffer');
  const parsedXml = new DOMParser().parseFromString(xml, 'application/xml');
  const boldRun = Array.from(parsedXml.getElementsByTagNameNS(wordNamespace, 'r')).find(
    (run) => run.getElementsByTagNameNS(wordNamespace, 'b').length > 0,
  );
  const boldText = Array.from(
    boldRun.getElementsByTagNameNS(wordNamespace, 't'),
  )
    .map((node) => node.textContent)
    .join('');

  assert.match(xml, /Xin chào/);
  assert.equal(boldText, 'mọi người');
  assert.deepEqual(image, Buffer.from([1, 2, 3, 4]));
  assert.equal(metadata.sourceText, 'Hello world');
  assert.equal(metadata.translatedText, 'Xin chào mọi người');
  assert.equal(metadata.sourceLanguage, 'en');
});

test('translates PDF text into the same page and returns the generated file in a bundle', async () => {
  const pdf = await PDFDocument.create();
  const page = pdf.addPage([600, 800]);
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  page.drawText('Hello world', { x: 50, y: 740, size: 12, font });
  const sourceBytes = Buffer.from(await pdf.save());

  const result = await translateDocumentBuffer(
    {
      file: { name: 'sample.pdf', bytes: sourceBytes },
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    },
    mockTranslator,
  );
  const { document, metadata } = await unpackTranslation(result);
  const translatedPdf = await PDFDocument.load(document);
  const parsedPdf = await pdfjs.getDocument({
    data: new Uint8Array(document),
    isEvalSupported: false,
    useSystemFonts: true,
  }).promise;
  const translatedPage = await parsedPdf.getPage(1);
  const translatedContent = await translatedPage.getTextContent();
  await parsedPdf.destroy();
  const translatedText = translatedContent.items.find(
    (item) => typeof item.str === 'string' && item.str.includes('Xin chào mọi người'),
  );

  assert.equal(translatedPdf.getPageCount(), 1);
  assert.ok(translatedText);
  assert.ok(Math.abs(translatedText.transform[4] - 50) < 0.1);
  assert.ok(Math.abs(translatedText.transform[5] - 740) < 0.1);
  assert.equal(metadata.sourceText, 'Hello world');
  assert.equal(metadata.translatedText, 'Xin chào mọi người');
});

test('preserves solid PDF backgrounds and source text color behind translated text', async () => {
  const pdf = await PDFDocument.create();
  const page = pdf.addPage([600, 800]);
  const background = rgb(44 / 255, 69 / 255, 112 / 255);
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  page.drawRectangle({ x: 0, y: 0, width: 600, height: 800, color: background });
  page.drawText('Hello world', {
    x: 50,
    y: 740,
    size: 12,
    font,
    color: rgb(1, 1, 1),
  });

  const result = await translateDocumentBuffer(
    {
      file: { name: 'colored.pdf', bytes: Buffer.from(await pdf.save()) },
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    },
    mockTranslator,
  );
  const { document } = await unpackTranslation(result);
  const parsedPdf = await pdfjs.getDocument({
    data: new Uint8Array(document),
    isEvalSupported: false,
    useSystemFonts: true,
  }).promise;
  const translatedPage = await parsedPdf.getPage(1);
  const operators = await translatedPage.getOperatorList();
  await parsedPdf.destroy();
  const fillColors = new Map();
  for (let index = 0; index < operators.fnArray.length; index++) {
    if (operators.fnArray[index] !== pdfjs.OPS.setFillRGBColor) continue;
    const color = operators.argsArray[index];
    const key = `${color[0]},${color[1]},${color[2]}`;
    fillColors.set(key, (fillColors.get(key) ?? 0) + 1);
  }

  assert.ok(fillColors.get('44,69,112') >= 2);
  assert.ok(fillColors.get('255,255,255') >= 2);
});

test('keeps separated PDF table columns in independent translation units', async () => {
  const pdf = await PDFDocument.create();
  const page = pdf.addPage([600, 800]);
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  for (const [text, x] of [
    ['Label', 50],
    ['First column', 200],
    ['Second column', 400],
  ]) {
    page.drawText(text, { x, y: 740, size: 12, font });
  }
  let batchText;

  await translateDocumentBuffer(
    {
      file: { name: 'table.pdf', bytes: Buffer.from(await pdf.save()) },
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    },
    async (_url, options) => {
      const { text } = JSON.parse(options.body);
      batchText = text;
      const boundary = '[[[DOC_PARAGRAPH_BOUNDARY]]]';
      return Response.json({
        success: true,
        result: {
          translated_text: text
            .split(boundary)
            .map((part) => `Dịch: ${part.trim()}`)
            .join(boundary),
        },
      });
    },
  );

  assert.deepEqual(
    batchText.split('[[[DOC_PARAGRAPH_BOUNDARY]]]').map((part) => part.trim()),
    ['Label', 'First column', 'Second column'],
  );
});

test('batches document paragraphs while preserving paragraph boundaries', async () => {
  let requestCount = 0;
  const result = await translateDocumentParagraphs(
    ['First paragraph.', 'Second paragraph.', 'Third paragraph.'],
    'en',
    'vi',
    async (_url, options) => {
      requestCount++;
      const { text } = JSON.parse(options.body);
      const boundary = '[[[DOC_PARAGRAPH_BOUNDARY]]]';
      return Response.json({
        success: true,
        result: {
          translated_text: text
            .split(boundary)
            .map((part) => `Dịch: ${part.trim()}`)
            .join(boundary),
        },
      });
    },
  );

  assert.equal(requestCount, 1);
  assert.deepEqual(result.translated_paragraphs, [
    'Dịch: First paragraph.',
    'Dịch: Second paragraph.',
    'Dịch: Third paragraph.',
  ]);
});

test('falls back to separate paragraph requests when a batch loses boundaries', async () => {
  let requestCount = 0;
  const result = await translateDocumentParagraphs(
    ['First paragraph.', 'Second paragraph.'],
    'en',
    'vi',
    async (_url, options) => {
      requestCount++;
      const { text } = JSON.parse(options.body);
      return Response.json({
        success: true,
        result: {
          translated_text: text.includes('[[[DOC_PARAGRAPH_BOUNDARY]]]')
            ? 'Dịch gộp'
            : `Dịch: ${text}`,
        },
      });
    },
  );

  assert.equal(requestCount, 3);
  assert.deepEqual(result.translated_paragraphs, [
    'Dịch: First paragraph.',
    'Dịch: Second paragraph.',
  ]);
});

test('rejects PDF output when the bundled font cannot render the target script', async () => {
  const pdf = await PDFDocument.create();
  const page = pdf.addPage([600, 800]);
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  page.drawText('Hello world', { x: 50, y: 740, size: 12, font });

  await assert.rejects(
    translateDocumentBuffer(
      {
        file: { name: 'sample.pdf', bytes: Buffer.from(await pdf.save()) },
        sourceLanguage: 'en',
        targetLanguage: 'ja',
      },
      async () =>
        Response.json({
          success: true,
          result: { translated_text: '日本語の文章' },
        }),
    ),
    { status: 422, type: 'unsupported_pdf_font' },
  );
});

test('rejects PDF text that cannot fit instead of returning a truncated document', async () => {
  const pdf = await PDFDocument.create();
  const page = pdf.addPage([600, 800]);
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  page.drawText('Hello world', { x: 50, y: 740, size: 12, font });

  await assert.rejects(
    translateDocumentBuffer(
      {
        file: { name: 'sample.pdf', bytes: Buffer.from(await pdf.save()) },
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      },
      async () =>
        Response.json({
          success: true,
          result: { translated_text: 'Dịch dài '.repeat(200) },
        }),
    ),
    { status: 422, type: 'pdf_layout_overflow' },
  );
});

test('accepts a multipart upload and rejects unsupported formats', async () => {
  const boundary = 'document-translation-test';
  const sourceBytes = await createDocx();
  const body = Buffer.concat([
    Buffer.from(
      `--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="sample.docx"\r\nContent-Type: application/vnd.openxmlformats-officedocument.wordprocessingml.document\r\n\r\n`,
    ),
    sourceBytes,
    Buffer.from(
      `\r\n--${boundary}\r\nContent-Disposition: form-data; name="source_language"\r\n\r\nen\r\n--${boundary}\r\nContent-Disposition: form-data; name="target_language"\r\n\r\nvi\r\n--${boundary}--\r\n`,
    ),
  ]);
  const request = Readable.from([body]);
  request.headers = { 'content-type': `multipart/form-data; boundary=${boundary}` };
  const result = await translateDocumentUpload(request, mockTranslator);
  assert.equal(result.fileName, 'sample_translated.docx');

  await assert.rejects(
    translateDocumentBuffer({
      file: { name: 'sample.txt', bytes: Buffer.from('Hello') },
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    }),
    { status: 415, type: 'unsupported_document' },
  );
});
