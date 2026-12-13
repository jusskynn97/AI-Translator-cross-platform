# Translator backend

Backend Node.js chạy riêng và kết nối PostgreSQL trên Supabase. Dùng Node.js 22 trở lên.

Chạy từ thư mục này bằng `npm ci` rồi `npm start`. Dùng `SUPABASE_DEV_DATABASE_URL` từ `.env.local` cục bộ. Mặc định server lắng nghe ở `127.0.0.1:8000`. Có thể đặt `BACKEND_PORT` để đổi cổng.

`GET /healthz` kiểm tra Supabase bằng truy vấn chỉ đọc. HTTP 200 nghĩa là database truy cập được. HTTP 503 nghĩa là kết nối database hoặc truy vấn thất bại. Server xác minh chứng chỉ và hostname bằng [CA công khai của Supabase](https://supabase.com/docs/guides/database/connecting-to-postgres#connect-to-your-database-with-ssl).

Cấu hình và mật khẩu nằm trong `.env.local` đã được Git bỏ qua. Các endpoint Flutter đang theo dõi trong `IMPLEMENTATION_PLAN.md` ở gốc repository.

## Phiên khách

- `POST /api/v1/auth/token/` nhận `device_id` và `platform` (`ANDROID` hoặc `IOS` trên điện thoại).
- `POST /api/v1/auth/refresh/` nhận `refresh` và cấp cặp token mới. Mỗi refresh token dùng một lần.
- Cả hai trả JSON trực tiếp với `access_token`, `refresh_token`, `token_type`, `expires_in` và `device_id`. Access token có hạn 15 phút, refresh token có hạn 30 ngày tính từ lúc cấp hoặc làm mới.

Schema nằm trong `supabase/migrations/20261211040203_guest_sessions.sql`. Migration đã được áp dụng bằng kết nối PostgreSQL lên project Supabase dev. Với project dev mới, chạy tệp SQL này trong Supabase SQL Editor trước khi dùng các endpoint phiên.

Chạy `npm run test:guest` từ thư mục backend để kiểm tra hợp đồng HTTP trên project dev. Kiểm thử dùng một định danh ngẫu nhiên và dọn phiên của chính nó. `device_id` là metadata thiết bị do client cung cấp. Khôi phục lịch sử cần thông tin xác thực riêng.

## Dịch văn bản online

`POST /api/v1/translations/text/` yêu cầu Bearer access token của phiên khách. Request nhận `text`, `source_language` và `target_language`. Dùng `auto` để backend nhận diện nguồn bằng TinyLD. Khi kết quả nhận diện thiếu chắc chắn, API yêu cầu chọn ngôn ngữ nguồn thủ công.

`POST /api/v1/translations/ocr/` nhận `blocks` (mỗi phần tử gồm `id`, `text`, `bbox`), `source_language` và `target_language`; trả lại các khối đã dịch theo đúng thứ tự và bbox. API nhận tối đa 50 khối, nhận diện nguồn một lần cho cả lô và dịch tối đa ba khối đồng thời.

`POST /api/v1/translations/document/` nhận multipart gồm `file`, `source_language` và `target_language`; chỉ nhận PDF/DOCX dưới 10 MB, tối đa 50.000 ký tự. Backend gom các đoạn liền nhau thành lô tối đa 4.500 ký tự để giảm số lần gọi model và dịch có thêm ngữ cảnh; tối đa ba lô chạy đồng thời. Nếu model làm mất ranh giới đoạn, backend tự dịch lại từng đoạn để không làm sai cấu trúc tài liệu. Backend trả một ZIP gồm tài liệu cùng định dạng và metadata bản dịch. App giải nén vào cache để preview; backend không lưu file đã tải lên hay file kết quả.

DOCX được cập nhật trong cấu trúc OOXML hiện có để giữ ảnh, bảng và định dạng gốc tối đa. PDF giữ nguyên các trang và ảnh; PDF.js tách các cột theo khoảng cách, đọc màu chữ và nền tô vector để che chữ cũ rồi đặt bản dịch theo tọa độ dòng gốc. Nền là ảnh hoặc gradient không thể khôi phục chính xác bằng cách này. Do bản dịch có thể dài hơn, cỡ chữ hoặc cách xuống dòng có thể thay đổi; nếu không đủ diện tích, API báo lỗi thay vì cắt mất nội dung. PDF scan không có lớp chữ chọn được chưa được hỗ trợ; ngôn ngữ đích cần có glyph trong font Inter để xuất PDF.

Chạy `npm run test:documents` để kiểm tra upload multipart, dịch/tạo PDF và DOCX, giữ tài nguyên ảnh và giới hạn đầu vào.

Giữ `TRANSLATION_PROVIDER=cloudflare` và cấu hình `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN` phía backend. Cloudflare Workers AI chạy M2M100. Mã `fil` dùng mã model `tl`, còn `zh-TW` dùng mã model `zh` kết hợp chuyển đổi chữ viết OpenCC. Kết quả trả về theo DTO Flutter, với `cached: false`.

Chạy `node test/translation.test.js` để kiểm tra nhận diện nguồn, danh mục ngôn ngữ, chuyển chữ phồn thể, lỗi quota mô phỏng và dịch OCR theo lô. Để thử Home trên Android, chạy `adb reverse tcp:8000 tcp:8000`, rồi chạy lệnh sau từ thư mục Flutter với backend đang hoạt động.

```sh
flutter drive --debug --keep-app-running -d DEVICE_ID \
  --dart-define=APP_BASE_URL=http://127.0.0.1:8000 \
  --driver=integration_test/driver.dart \
  --target=integration_test/home_online_translation_test.dart
```

## Phản hồi

`POST /api/v1/feedbacks/` yêu cầu access token và nhận `content`, `email`. Email có thể bỏ trống. Flutter gửi thêm `Idempotency-Key` cho mỗi nội dung đang gửi để thao tác thử lại cùng yêu cầu không tạo phản hồi trùng. API trả HTTP 201 sau khi lưu và trả mã bản ghi trong `data.id`.

Schema ở `supabase/migrations/20261211093443_feedback.sql`. Chạy `BACKEND_PORT=8001 npm start` rồi chạy `npm run test:feedback` trong terminal khác để kiểm tra trên Supabase dev. Bài test tự dọn các bản ghi nó tạo.

Để kiểm thử trên Redmi, giữ backend ở cổng 8001, chạy `node test/feedback-device-proxy.js` trong thư mục backend và `adb reverse tcp:8002 tcp:8002`. Proxy kiểm thử đóng cổng sau hai lần gửi thành công. Từ thư mục Flutter, chạy:

```sh
flutter drive --debug --keep-app-running -d DEVICE_ID \
  --dart-define=APP_BASE_URL=http://127.0.0.1:8002 \
  --dart-define=FEEDBACK_TEST_RUN=redmi-feedback-example \
  --driver=integration_test/driver.dart \
  --target=integration_test/feedback_test.dart
```

Dùng một giá trị `FEEDBACK_TEST_RUN` khác cho mỗi lượt để truy vấn hai phản hồi thử nghiệm theo tiền tố. Cài lại APK debug thường sau khi chạy Flutter Drive.

## Kết quả dịch trên Home

- `POST /api/v1/translations/reports/` nhận access token, `request_id` và bản chụp nội dung người dùng chọn báo lỗi. Báo cáo nằm trong `translator_private.translation_reports`. Migration ở `supabase/migrations/20261211095504_translation_reports.sql`. Cùng một báo cáo gửi lại giữ nguyên mã bản ghi.
- `POST /api/v1/dictionary/lookup/` lấy ví dụ và định nghĩa theo ngôn ngữ nguồn từ Wiktionary. API có thể trả danh sách rỗng khi từ điển thiếu mục từ hoặc ví dụ. Thẻ Translation dùng kết quả Cloudflare đang có trên Home. Nguồn từ điển được gắn liên kết trong app. [Wiktionary REST API](https://www.mediawiki.org/wiki/Wikimedia_REST_API)
- `npm run test:details` kiểm tra lưu báo lỗi, chống gửi lặp, tra từ tiếng Anh/Việt và mục từ trống. Bài test dùng project dev và xóa báo cáo thử sau khi xác minh.

### History and notifications

- `POST /api/v1/history/sync/` uses a guest bearer token and the private `X-History-Recovery` header. Send `{ "operations": [] }` to read up to 200 recent records. The app queues save, pin, delete, and clear operations with unique operation IDs. The server stores a SHA-256 hash of the recovery code and removes stored texts when items are deleted.
- `POST /api/v1/notifications/installations/` uses a guest bearer token and accepts `installation_id` and `fcm_token`. One record per installation keeps the latest token.
- Apply the history and notification migrations in `supabase/migrations` before starting the server.
- To verify backend contracts against the dev database, start the server and run `TEST_BACKEND_URL=http://127.0.0.1:8000 node --env-file-if-exists=.env.local --test test/*.test.js`.

### Voice transcription

`POST /api/v1/speech/transcriptions/` accepts a guest bearer token, a short base64 WAV recording in `audio`, and an optional language code in `language`. The response contains `text` and `language`. The server calls Workers AI Whisper with the existing Cloudflare settings, using a bounded timeout. The endpoint does not write recordings to disk or PostgreSQL.
