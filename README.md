# AI Language Translator for Android

## Requirements

Flutter 3.41.9, JDK 17, Android SDK 36, Platform-Tools (`adb`), NDK 28.2.13676358, CMake 3.22.1, and Node.js 22+ for the backend. Enable USB debugging on your Android phone and (if prompted) authorize the computer.

## Run with online features

1. On a new Supabase project, run the SQL files in [backend/supabase/migrations](backend/supabase/migrations) in filename order. If the team already set up the Supabase database, skip this step.
2. From the repository root, configure and start the backend.

   Set `SUPABASE_DEV_DATABASE_URL`, `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, and `TRANSLATION_PROVIDER=cloudflare` in `backend/.env.local`. Get the team values privately and keep this file outside Git.

   ```bash
   cd backend
   npm ci
   npm start
   ```

3. Keep the backend terminal open. In another terminal at the repository root, run the app.

   ```bash
   cd language-translator
   flutter pub get
   adb devices
   adb reverse tcp:8000 tcp:8000
   flutter run
   ```

   The mobile app uses `http://10.0.2.2:8000` by default for the local backend. `adb reverse` forwards that address from the Android device to the computer. When online, translations use this API; if it is unreachable, the app reports an error instead of silently switching to on-device translation. On-device translation remains available while offline. If several devices are connected, use `adb -s <serial>` and `flutter run -d <serial>`. Run `adb reverse` again after reconnecting if online features cannot reach the backend. Override the URL when needed with `--dart-define=APP_BASE_URL=http://<host>:<port>`.

## Offline and Premium

In **Settings → Manage offline packs**, download the translation packs for your languages and the **Offline speech** model (~161 MB) for Voice and Conversation. Once installed, these features work without USB or the backend. Turn on **Settings → Premium demo** to try document translation.
