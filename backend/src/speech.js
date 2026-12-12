import { ApiError, readBody } from './api-error.js';

const maxAudioBytes = 32_000 * 25 + 256;
const maxEncodedLength = Math.ceil(maxAudioBytes / 3) * 4;
const locale = /^[a-z]{2,3}(?:-[a-z]{2,4})?$/i;
const model = '@cf/openai/whisper-large-v3-turbo';

export async function transcribeSpeech(request, fetchImpl = fetch) {
  const { audio, language } = await readBody(request, maxEncodedLength + 256);
  if (typeof audio !== 'string' || audio.length > maxEncodedLength ||
      audio.length % 4 || !/^[A-Za-z0-9+/]+={0,2}$/.test(audio) ||
      (language != null && (typeof language !== 'string' || !locale.test(language)))) {
    throw new ApiError(400, 'invalid_audio', 'Send a short WAV recording and a valid language.');
  }
  const wav = Buffer.from(audio, 'base64');
  if (wav.length < 44 || wav.length > maxAudioBytes ||
      wav.toString('ascii', 0, 4) !== 'RIFF' || wav.toString('ascii', 8, 12) !== 'WAVE') {
    throw new ApiError(400, 'invalid_audio', 'The WAV recording is missing or invalid.');
  }

  const account = process.env.CLOUDFLARE_ACCOUNT_ID;
  const token = process.env.CLOUDFLARE_API_TOKEN;
  if (process.env.TRANSLATION_PROVIDER !== 'cloudflare' || !/^[a-f0-9]{32}$/i.test(account ?? '') || !token) {
    throw new ApiError(503, 'speech_unavailable', 'Online speech recognition is not configured.');
  }

  const code = language === 'fil' ? 'tl' : language?.toLowerCase().split('-')[0];
  let response;
  let body;
  try {
    response = await fetchImpl(`https://api.cloudflare.com/client/v4/accounts/${account}/ai/run/${model}`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        audio,
        ...(code && { language: code }),
        task: 'transcribe',
        vad_filter: true,
        condition_on_previous_text: false,
      }),
      redirect: 'error',
      signal: AbortSignal.timeout(18_000),
    });
    body = await response.json().catch(() => null);
  } catch (error) {
    if (error.name === 'TimeoutError') {
      throw new ApiError(504, 'speech_timeout', 'Speech recognition took too long. Try a shorter recording.');
    }
    throw new ApiError(502, 'speech_failed', 'Cannot reach the speech recognition service.');
  }

  if (response.status === 429) {
    throw new ApiError(429, 'speech_quota', 'Online speech recognition is busy or has reached its quota.');
  }
  const result = body?.result;
  if (!response.ok || !body?.success || typeof result?.text !== 'string') {
    throw new ApiError(502, 'speech_failed', 'The speech service could not transcribe this recording.');
  }
  const detected = result.transcription_info?.language;
  return {
    text: result.text.trim(),
    language: language ?? (typeof detected === 'string' && locale.test(detected) ? detected : null),
  };
}
