import Busboy from 'busboy';
import fontkit from '@pdf-lib/fontkit';
import { DOMParser, XMLSerializer } from '@xmldom/xmldom';
import { PDFDocument, rgb } from 'pdf-lib';
import * as pdfjs from 'pdfjs-dist/legacy/build/pdf.mjs';
import JSZip from 'jszip';
import { readFile } from 'node:fs/promises';
import { translateDocumentParagraphs } from './translation.js';
import { ApiError } from './api-error.js';

const maxUploadBytes = 10 * 1024 * 1024;
const maxBundleBytes = 50 * 1024 * 1024;
const maxDocumentPages = 300;
const maxDocumentXmlBytes = 5 * 1024 * 1024;
const wordNamespace = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
const xmlNamespace = 'http://www.w3.org/XML/1998/namespace';
const fontUrl = new URL('../../language-translator/asset/font/Inter-Regular.ttf', import.meta.url);

function parseUpload(request) {
  const contentType = request.headers['content-type'] ?? '';
  if (!contentType.toLowerCase().startsWith('multipart/form-data;')) {
    throw new ApiError(415, 'unsupported_media_type', 'Upload a PDF or DOCX file as multipart form data.');
  }

  let parser;
  try {
    parser = Busboy({
      headers: request.headers,
      limits: { files: 1, fields: 2, parts: 3, fileSize: maxUploadBytes, fieldSize: 64 },
    });
  } catch {
    throw new ApiError(400, 'invalid_upload', 'The document upload is malformed.');
  }

  return new Promise((resolve, reject) => {
    const fields = {};
    let file;
    let parseError;

    parser.on('field', (name, value) => {
      if (!['source_language', 'target_language'].includes(name) || fields[name] !== undefined) {
        parseError ??= new ApiError(400, 'invalid_upload', 'The document upload has invalid fields.');
        return;
      }
      fields[name] = value;
    });
    parser.on('file', (name, stream, info) => {
      if (name !== 'file' || file) {
        parseError ??= new ApiError(400, 'invalid_upload', 'Upload exactly one file in the file field.');
        stream.resume();
        return;
      }
      const chunks = [];
      stream.on('limit', () => {
        parseError ??= new ApiError(413, 'file_too_large', 'Documents must be smaller than 10 MB.');
      });
      stream.on('data', (chunk) => chunks.push(chunk));
      stream.on('end', () => {
        if (!stream.truncated) {
          file = {
            name: info.filename,
            mimeType: info.mimeType,
            bytes: Buffer.concat(chunks),
          };
        }
      });
    });
    parser.on('filesLimit', () => {
      parseError ??= new ApiError(400, 'invalid_upload', 'Upload exactly one document.');
    });
    parser.on('fieldsLimit', () => {
      parseError ??= new ApiError(400, 'invalid_upload', 'The document upload has too many fields.');
    });
    parser.on('error', () => {
      reject(new ApiError(400, 'invalid_upload', 'The document upload is malformed.'));
    });
    parser.on('finish', () => {
      if (parseError) {
        reject(parseError);
      } else if (!file || !fields.source_language || !fields.target_language) {
        reject(new ApiError(400, 'invalid_upload', 'Provide a file, source language, and target language.'));
      } else {
        resolve({ file, fields });
      }
    });
    request.pipe(parser);
  });
}

function getExtension(fileName) {
  return fileName.replace(/\\/g, '/').split('/').pop()?.split('.').pop()?.toLowerCase() ?? '';
}

function safeFileName(fileName, extension) {
  const fileBaseName = fileName.replace(/\\/g, '/').split('/').pop() ?? '';
  const baseName = fileBaseName
    .replace(/\.[^.]+$/, '')
    .replace(/[^a-zA-Z0-9._-]/g, '_')
    .slice(0, 100) || 'translated-document';
  return `${baseName}_translated.${extension}`;
}

function splitTranslationByRunLengths(text, originalParts) {
  const totalWeight = originalParts.reduce((total, part) => total + part.length, 0);
  if (originalParts.length <= 1 || totalWeight === 0) return [text];

  const tokens = text.match(/\S+\s*/gu) ?? [];
  const parts = [];
  let tokenIndex = 0;
  let translatedLength = 0;
  let originalLength = 0;
  for (let index = 0; index < originalParts.length - 1; index++) {
    originalLength += originalParts[index].length;
    const targetLength =
      (text.length * originalLength) / totalWeight - translatedLength;
    let part = '';
    while (tokenIndex < tokens.length && targetLength > 0) {
      const nextPart = part + tokens[tokenIndex];
      if (
        part &&
        Math.abs(nextPart.length - targetLength) >=
          Math.abs(part.length - targetLength)
      ) {
        break;
      }
      part = nextPart;
      tokenIndex++;
      if (part.length >= targetLength) break;
    }
    translatedLength += part.length;
    parts.push(part);
  }
  parts.push(tokens.slice(tokenIndex).join(''));
  return parts;
}

function validateUpload(file, sourceLanguage, targetLanguage) {
  if (!file.bytes.length || file.bytes.length > maxUploadBytes) {
    throw new ApiError(413, 'file_too_large', 'Documents must be smaller than 10 MB.');
  }
  if (typeof sourceLanguage !== 'string' || typeof targetLanguage !== 'string') {
    throw new ApiError(422, 'unsupported_language', 'The selected language is unavailable online.');
  }

  const extension = getExtension(file.name);
  if (
    (extension === 'pdf' && file.bytes.subarray(0, 5).toString('ascii') !== '%PDF-') ||
    (extension === 'docx' &&
      !(file.bytes[0] === 0x50 && file.bytes[1] === 0x4b))
  ) {
    throw new ApiError(400, 'invalid_document', 'The uploaded file does not match its format.');
  }
  if (!['pdf', 'docx'].includes(extension)) {
    throw new ApiError(415, 'unsupported_document', 'Only PDF and DOCX files can be translated online.');
  }
  return extension;
}

function textFromLine(items) {
  const ordered = [...items].sort((a, b) => a.transform[4] - b.transform[4]);
  let text = '';
  let previous;
  for (const item of ordered) {
    if (previous) {
      const gap = item.transform[4] - (previous.transform[4] + previous.width);
      if (gap > Math.max(1, item.height * 0.18) && !/\s$/.test(text) && !/^\s/.test(item.str)) {
        text += ' ';
      }
    }
    text += item.str;
    previous = item;
  }
  return text.trim();
}

function splitPdfLine(items) {
  const ordered = [...items].sort((a, b) => a.transform[4] - b.transform[4]);
  const segments = [];
  let current = [];
  let previous;
  for (const item of ordered) {
    const gap = previous
      ? item.transform[4] - (previous.transform[4] + previous.width)
      : 0;
    const gapThreshold = Math.max(
      12,
      (item.height || 0) * 0.9,
      (previous?.height || 0) * 0.9,
    );
    if (current.length && gap > gapThreshold) {
      segments.push(current);
      current = [];
    }
    current.push(item);
    previous = item;
  }
  if (current.length) segments.push(current);
  return segments;
}

function multiplyMatrices(left, right) {
  return [
    left[0] * right[0] + left[2] * right[1],
    left[1] * right[0] + left[3] * right[1],
    left[0] * right[2] + left[2] * right[3],
    left[1] * right[2] + left[3] * right[3],
    left[0] * right[4] + left[2] * right[5] + left[4],
    left[1] * right[4] + left[3] * right[5] + left[5],
  ];
}

function getColorComponents(values, scale = 1) {
  const components = [0, 1, 2].map((index) => values?.[index] ?? 0);
  return components.map((value) => Math.max(0, Math.min(1, value / scale)));
}

function getFillColor(operator, args) {
  if (operator === pdfjs.OPS.setFillRGBColor) {
    const scale = Math.max(args?.[0] ?? 0, args?.[1] ?? 0, args?.[2] ?? 0) > 1
      ? 255
      : 1;
    return getColorComponents(args, scale);
  }
  if (operator === pdfjs.OPS.setFillGray) {
    const gray = Math.max(0, Math.min(1, args?.[0] ?? 0));
    return [gray, gray, gray];
  }
  if (operator === pdfjs.OPS.setFillCMYKColor) {
    const cyan = args?.[0] ?? 0;
    const magenta = args?.[1] ?? 0;
    const yellow = args?.[2] ?? 0;
    const black = args?.[3] ?? 0;
    return [
      (1 - cyan) * (1 - black),
      (1 - magenta) * (1 - black),
      (1 - yellow) * (1 - black),
    ];
  }
  return undefined;
}

function getRectangleBounds(args, matrix) {
  const pathOperations = args?.[0];
  const coordinates = args?.[1];
  const bounds = args?.[2];
  const rectanglePath =
    pathOperations?.length === 1 && pathOperations[0] === 19;
  const lineRectanglePath =
    pathOperations?.length === 5 &&
    pathOperations[0] === 13 &&
    pathOperations[1] === 14 &&
    pathOperations[2] === 14 &&
    pathOperations[3] === 14 &&
    pathOperations[4] === 18 &&
    coordinates?.length === 8 &&
    new Set([coordinates[0], coordinates[2], coordinates[4], coordinates[6]]).size === 2 &&
    new Set([coordinates[1], coordinates[3], coordinates[5], coordinates[7]]).size === 2;
  if ((!rectanglePath && !lineRectanglePath) || bounds?.length !== 4) {
    return undefined;
  }

  const [left, bottom, right, top] = bounds;
  const corners = [
    [left, bottom],
    [left, top],
    [right, bottom],
    [right, top],
  ].map(([x, y]) => [
    matrix[0] * x + matrix[2] * y + matrix[4],
    matrix[1] * x + matrix[3] * y + matrix[5],
  ]);
  return {
    left: Math.min(...corners.map(([x]) => x)),
    right: Math.max(...corners.map(([x]) => x)),
    bottom: Math.min(...corners.map(([, y]) => y)),
    top: Math.max(...corners.map(([, y]) => y)),
  };
}

function getGlyphs(args, operator) {
  const glyphs = operator === pdfjs.OPS.nextLineSetSpacingShowText
    ? args?.[2]
    : args?.[0];
  if (!Array.isArray(glyphs)) return [];
  return glyphs.flatMap((glyph) => {
    if (typeof glyph === 'number') return [];
    const text = typeof glyph === 'string' ? glyph : glyph?.unicode;
    return typeof text === 'string' ? [text] : [];
  });
}

function getDominantColor(colors, fallback) {
  const counts = new Map();
  for (const color of colors.filter(Boolean)) {
    const key = color.map((component) => Math.round(component * 255)).join(',');
    const entry = counts.get(key) ?? { color, count: 0 };
    entry.count++;
    counts.set(key, entry);
  }
  return [...counts.values()].sort((left, right) => right.count - left.count)[0]?.color ?? fallback;
}

function normalizeTextForStyleMatching(text) {
  let normalized = '';
  const sourceIndices = [];
  for (let index = 0; index < text.length;) {
    const character = String.fromCodePoint(text.codePointAt(index));
    if (!/\s/u.test(character)) {
      normalized += character;
      for (let offset = 0; offset < character.length; offset++) {
        sourceIndices.push(index + offset);
      }
    }
    index += character.length;
  }
  return { normalized, sourceIndices };
}

async function extractPdfPresentation(page, contentItems) {
  const operatorList = await page.getOperatorList();
  const textOperators = new Set([
    pdfjs.OPS.showText,
    pdfjs.OPS.showSpacedText,
    pdfjs.OPS.nextLineShowText,
    pdfjs.OPS.nextLineSetSpacingShowText,
  ]);
  const fillOperators = new Set([
    pdfjs.OPS.fill,
    pdfjs.OPS.eoFill,
    pdfjs.OPS.fillStroke,
    pdfjs.OPS.eoFillStroke,
  ]);
  const stateStack = [];
  const identity = [1, 0, 0, 1, 0, 0];
  let matrix = identity;
  let fillColor = [0, 0, 0];
  let pendingRectangle;
  const rectangles = [];
  const glyphs = [];

  for (let index = 0; index < operatorList.fnArray.length; index++) {
    const operator = operatorList.fnArray[index];
    const args = operatorList.argsArray[index];
    if (operator === pdfjs.OPS.save) {
      stateStack.push({ matrix, fillColor });
      continue;
    }
    if (operator === pdfjs.OPS.restore) {
      const state = stateStack.pop();
      if (state) ({ matrix, fillColor } = state);
      continue;
    }
    if (operator === pdfjs.OPS.transform) {
      matrix = multiplyMatrices(matrix, args);
      continue;
    }

    const nextFillColor = getFillColor(operator, args);
    if (nextFillColor) {
      fillColor = nextFillColor;
      continue;
    }
    if (operator === pdfjs.OPS.constructPath) {
      pendingRectangle = getRectangleBounds(args, matrix);
      continue;
    }
    if (fillOperators.has(operator)) {
      if (pendingRectangle) {
        rectangles.push({ ...pendingRectangle, color: fillColor });
      }
      pendingRectangle = undefined;
      continue;
    }
    if (operator === pdfjs.OPS.endPath) {
      pendingRectangle = undefined;
      continue;
    }
    if (textOperators.has(operator)) {
      for (const text of getGlyphs(args, operator)) {
        for (let characterIndex = 0; characterIndex < text.length; characterIndex++) {
          glyphs.push({ character: text[characterIndex], color: fillColor });
        }
      }
    }
  }

  const emittedText = glyphs.map(({ character }) => character).join('');
  const normalizedGlyphs = normalizeTextForStyleMatching(emittedText);
  const normalizedGlyphColors = normalizedGlyphs.sourceIndices.map(
    (sourceIndex) => glyphs[sourceIndex].color,
  );
  const textColors = new Map();
  let searchOffset = 0;
  for (const item of contentItems) {
    if (typeof item.str !== 'string') continue;
    const normalizedItem = normalizeTextForStyleMatching(item.str).normalized;
    if (!normalizedItem) continue;
    let matchIndex = normalizedGlyphs.normalized.indexOf(normalizedItem, searchOffset);
    if (matchIndex < 0) {
      matchIndex = normalizedGlyphs.normalized.indexOf(normalizedItem);
    }
    if (matchIndex < 0) continue;
    textColors.set(
      item,
      getDominantColor(
        normalizedGlyphColors.slice(matchIndex, matchIndex + normalizedItem.length),
        [0, 0, 0],
      ),
    );
    searchOffset = matchIndex + normalizedItem.length;
  }

  return { rectangles, textColors };
}

function findLineBackground(line, rectangles) {
  const lineTop = line.y + line.fontSize * 0.75;
  const lineBottom = line.y - line.fontSize * 0.35;
  const lineCenter = (line.x + line.right) / 2;
  let backgroundColor = [1, 1, 1];
  for (const rectangle of rectangles) {
    if (
      lineCenter >= rectangle.left &&
      lineCenter <= rectangle.right &&
      line.y >= rectangle.bottom &&
      line.y <= rectangle.top &&
      lineTop > rectangle.bottom &&
      lineBottom < rectangle.top
    ) {
      backgroundColor = rectangle.color;
    }
  }
  return backgroundColor;
}

function groupPdfParagraphs(items, presentation) {
  const lines = [];
  let current = [];
  let baseline;
  for (const item of items) {
    const itemBaseline = item.transform[5];
    const itemHeight = Math.max(item.height || 0, Math.abs(item.transform[3]), 1);
    if (current.length && Math.abs(itemBaseline - baseline) > itemHeight * 0.35) {
      lines.push(current);
      current = [];
    }
    current.push(item);
    baseline = itemBaseline;
    if (item.hasEOL) {
      lines.push(current);
      current = [];
      baseline = undefined;
    }
  }
  if (current.length) lines.push(current);

  const paragraphs = [];
  for (const lineItems of lines) {
    for (const segment of splitPdfLine(lineItems)) {
      const text = textFromLine(segment);
      if (!text) continue;
      const x = Math.min(...segment.map((item) => item.transform[4]));
      const right = Math.max(...segment.map((item) => item.transform[4] + item.width));
      const y = Math.max(...segment.map((item) => item.transform[5]));
      const fontSize = Math.max(
        ...segment.map((item) => item.height || Math.abs(item.transform[3]) || 1),
      );
      const line = {
        items: segment,
        text,
        x,
        right,
        y,
        fontSize,
        textColor: getDominantColor(
          segment.map((item) => presentation.textColors.get(item)),
          [0, 0, 0],
        ),
      };
      line.backgroundColor = findLineBackground(line, presentation.rectangles);
      const previous = paragraphs.at(-1);
      const previousLine = previous?.lines.at(-1);
      const verticalGap = previousLine ? previousLine.y - line.y : Infinity;
      const isSameParagraph =
        previousLine &&
        verticalGap >= fontSize * 0.45 &&
        verticalGap <= fontSize * 1.8 &&
        Math.abs(previousLine.x - line.x) <= fontSize * 3;
      if (isSameParagraph) {
        previous.lines.push(line);
        previous.text += ` ${text}`;
      } else {
        paragraphs.push({ text, lines: [line] });
      }
    }
  }
  return paragraphs;
}

async function extractPdfParagraphs(bytes) {
  let pdf;
  try {
    const task = pdfjs.getDocument({
      data: new Uint8Array(bytes),
      isEvalSupported: false,
      useSystemFonts: true,
    });
    pdf = await task.promise;
    if (pdf.numPages > maxDocumentPages) {
      throw new ApiError(413, 'document_too_large', 'PDF files may not exceed 300 pages.');
    }

    const pages = [];
    for (let pageNumber = 1; pageNumber <= pdf.numPages; pageNumber++) {
      const page = await pdf.getPage(pageNumber);
      const content = await page.getTextContent();
      const presentation = await extractPdfPresentation(page, content.items);
      pages.push({
        pageNumber,
        width: page.view[2] - page.view[0],
        height: page.view[3] - page.view[1],
        paragraphs: groupPdfParagraphs(
          content.items.filter((item) => typeof item.str === 'string' && item.str.trim()),
          presentation,
        ),
      });
    }
    return pages;
  } catch (error) {
    if (error instanceof ApiError) throw error;
    throw new ApiError(400, 'invalid_pdf', 'The PDF is invalid, encrypted, or cannot be read.');
  } finally {
    await pdf?.destroy();
  }
}

function wrapText(text, font, fontSize, maxWidth) {
  const lines = [];
  let line = '';
  for (const word of text.split(/\s+/).filter(Boolean)) {
    const candidate = line ? `${line} ${word}` : word;
    if (font.widthOfTextAtSize(candidate, fontSize) <= maxWidth) {
      line = candidate;
      continue;
    }
    if (line) lines.push(line);
    line = '';
    for (const character of word) {
      const next = line + character;
      if (line && font.widthOfTextAtSize(next, fontSize) > maxWidth) {
        lines.push(line);
        line = character;
      } else {
        line = next;
      }
    }
  }
  if (line) lines.push(line);
  return lines;
}

async function renderPdfTranslation(inputBytes, pages, translatedParagraphs) {
  let document;
  try {
    document = await PDFDocument.load(inputBytes);
    document.registerFontkit(fontkit);
    const fontBytes = await readFile(fontUrl);
    const fontFace = fontkit.create(fontBytes);
    const font = await document.embedFont(fontBytes, { subset: true });
    let translationIndex = 0;

    for (const pageLayout of pages) {
      const page = document.getPage(pageLayout.pageNumber - 1);
      const { width: pageWidth, height: pageHeight } = page.getSize();
      for (const paragraph of pageLayout.paragraphs) {
        const translatedText = translatedParagraphs[translationIndex++];
        const renderedText = translatedText.replace(/\s+/gu, ' ').trim();
        if (
          [...renderedText].some(
            (character) => fontFace.glyphForCodePoint(character.codePointAt(0)).id === 0,
          )
        ) {
          throw new ApiError(
            422,
            'unsupported_pdf_font',
            'The selected language uses characters that the PDF output font does not support.',
          );
        }

        const boxLeft = Math.max(
          0,
          Math.min(pageWidth, paragraph.lines[0].x),
        );
        const boxRight = Math.min(pageWidth, Math.max(...paragraph.lines.map((line) => line.right)));
        const sourceFontSize = Math.max(5, Math.min(24, paragraph.lines[0].fontSize));
        const topY = Math.min(
          pageHeight,
          paragraph.lines[0].y + sourceFontSize * 0.75,
        );
        const bottomY = Math.max(
          0,
          paragraph.lines.at(-1).y - sourceFontSize * 0.4,
        );
        const boxWidth = Math.max(8, boxRight - boxLeft);
        const boxHeight = Math.max(sourceFontSize, topY - bottomY);

        for (const line of paragraph.lines) {
          const x = Math.max(0, line.x - 1);
          const right = Math.min(pageWidth, line.right + 1);
          const y = Math.max(0, line.y - line.fontSize * 0.35);
          page.drawRectangle({
            x,
            y,
            width: Math.max(1, right - x),
            height: Math.min(pageHeight - y, line.fontSize * 1.15),
            color: rgb(...line.backgroundColor),
          });
        }

        let fontSize = sourceFontSize;
        let lines = wrapText(renderedText, font, fontSize, boxWidth);
        if (lines.length * fontSize * 1.15 > boxHeight) {
          let minFontSize = 2;
          let maxFontSize = sourceFontSize;
          let fittingFontSize;
          let fittingLines;
          for (let attempt = 0; attempt < 8; attempt++) {
            const candidateFontSize = (minFontSize + maxFontSize) / 2;
            const candidateLines = wrapText(
              renderedText,
              font,
              candidateFontSize,
              boxWidth,
            );
            if (candidateLines.length * candidateFontSize * 1.15 <= boxHeight) {
              fittingFontSize = candidateFontSize;
              fittingLines = candidateLines;
              maxFontSize = candidateFontSize;
            } else {
              minFontSize = candidateFontSize;
            }
          }
          if (fittingFontSize !== undefined && fittingLines !== undefined) {
            fontSize = fittingFontSize;
            lines = fittingLines;
          } else {
            fontSize = 2;
            lines = wrapText(renderedText, font, fontSize, boxWidth);
          }
        }
        if (lines.length * fontSize * 1.15 > boxHeight) {
          throw new ApiError(
            422,
            'pdf_layout_overflow',
            'The translated text cannot fit in the original PDF text area without truncation.',
          );
        }
        const lineHeight = fontSize * 1.15;
        let y = paragraph.lines[0].y;
        for (const textLine of lines) {
          page.drawText(textLine, {
            x: boxLeft,
            y,
            size: fontSize,
            font,
            color: rgb(...paragraph.lines[0].textColor),
            maxWidth: boxWidth,
          });
          y -= lineHeight;
        }
      }
    }

    return Buffer.from(await document.save());
  } catch (error) {
    if (error instanceof ApiError) throw error;
    throw new ApiError(400, 'invalid_pdf', 'The translated PDF could not be generated.');
  }
}

async function translatePdf(bytes, sourceLanguage, targetLanguage, fetchImpl) {
  const pages = await extractPdfParagraphs(bytes);
  const paragraphs = pages.flatMap((page) => page.paragraphs);
  const sourceParagraphs = paragraphs.map(({ text }) => text);
  const translated = await translateDocumentParagraphs(
    sourceParagraphs,
    sourceLanguage,
    targetLanguage,
    fetchImpl,
  );
  const outputBytes = await renderPdfTranslation(
    bytes,
    pages,
    translated.translated_paragraphs,
  );
  return {
    bytes: outputBytes,
    sourceLanguage: translated.source_language,
    sourceText: sourceParagraphs.join('\n\n'),
    translatedText: translated.translated_paragraphs.join('\n\n'),
  };
}

async function translateDocx(bytes, sourceLanguage, targetLanguage, fetchImpl) {
  let archive;
  try {
    archive = await JSZip.loadAsync(bytes);
  } catch {
    throw new ApiError(400, 'invalid_docx', 'The DOCX file is invalid or cannot be opened.');
  }

  const xmlPaths = Object.keys(archive.files).filter((path) =>
    /^word\/(?:document|header\d*|footer\d*|footnotes|endnotes|comments)\.xml$/.test(path),
  );
  const parsedFiles = [];
  const translationUnits = [];
  for (const path of xmlPaths) {
    const zipEntry = archive.file(path);
    if (!zipEntry) continue;
    const xmlBytes = await zipEntry.async('nodebuffer');
    if (xmlBytes.length > maxDocumentXmlBytes) {
      throw new ApiError(413, 'document_too_large', 'DOCX document text is too large.');
    }
    let document;
    try {
      document = new DOMParser({
        onError(level, message) {
          if (level !== 'warning') {
            throw new Error(message);
          }
        },
      }).parseFromString(xmlBytes.toString('utf8'), 'application/xml');
    } catch {
      throw new ApiError(400, 'invalid_docx', 'The DOCX document XML is invalid.');
    }
    const paragraphs = Array.from(document.getElementsByTagNameNS(wordNamespace, 'p'));
    for (const paragraph of paragraphs) {
      const textNodes = Array.from(paragraph.getElementsByTagNameNS(wordNamespace, 't'));
      const originalParts = textNodes.map((node) => node.textContent ?? '');
      const text = originalParts.join('');
      if (text.trim()) translationUnits.push({ text, textNodes, originalParts });
    }
    parsedFiles.push({ path, document });
  }

  if (!parsedFiles.some(({ path }) => path === 'word/document.xml')) {
    throw new ApiError(400, 'invalid_docx', 'The DOCX document body is missing.');
  }
  const translated = await translateDocumentParagraphs(
    translationUnits.map(({ text }) => text),
    sourceLanguage,
    targetLanguage,
    fetchImpl,
  );
  for (let index = 0; index < translationUnits.length; index++) {
    const { textNodes, originalParts } = translationUnits[index];
    const translatedParts = splitTranslationByRunLengths(
      translated.translated_paragraphs[index],
      originalParts,
    );
    textNodes.forEach((node, nodeIndex) => {
      node.textContent = translatedParts[nodeIndex] ?? '';
      if (/^\s|\s$/.test(node.textContent ?? '')) {
        node.setAttributeNS(xmlNamespace, 'xml:space', 'preserve');
      }
    });
  }
  const serializer = new XMLSerializer();
  for (const { path, document } of parsedFiles) {
    archive.file(path, serializer.serializeToString(document));
  }
  const outputBytes = await archive.generateAsync({
    type: 'nodebuffer',
    compression: 'DEFLATE',
    compressionOptions: { level: 6 },
  });
  return {
    bytes: outputBytes,
    sourceLanguage: translated.source_language,
    sourceText: translationUnits.map(({ text }) => text).join('\n\n'),
    translatedText: translated.translated_paragraphs.join('\n\n'),
  };
}

export async function translateDocumentBuffer(
  { file, sourceLanguage = 'auto', targetLanguage },
  fetchImpl = fetch,
) {
  const extension = validateUpload(file, sourceLanguage, targetLanguage);
  const translated =
    extension === 'pdf'
      ? await translatePdf(file.bytes, sourceLanguage, targetLanguage, fetchImpl)
      : await translateDocx(file.bytes, sourceLanguage, targetLanguage, fetchImpl);
  const documentName = safeFileName(file.name, extension);
  const bundle = new JSZip();
  bundle.file(documentName, translated.bytes, { binary: true, compression: 'STORE' });
  bundle.file(
    'translation.json',
    JSON.stringify({
      sourceText: translated.sourceText,
      translatedText: translated.translatedText,
      sourceLanguage: translated.sourceLanguage,
      targetLanguage,
    }),
  );
  const bundleBytes = await bundle.generateAsync({ type: 'nodebuffer', compression: 'STORE' });
  if (bundleBytes.length > maxBundleBytes) {
    throw new ApiError(413, 'translated_file_too_large', 'The translated file is too large to return.');
  }
  return {
    bytes: bundleBytes,
    fileName: documentName,
    sourceLanguage: translated.sourceLanguage,
  };
}

export async function translateDocumentUpload(request, fetchImpl = fetch) {
  const { file, fields } = await parseUpload(request);
  return translateDocumentBuffer(
    {
      file,
      sourceLanguage: fields.source_language,
      targetLanguage: fields.target_language,
    },
    fetchImpl,
  );
}
