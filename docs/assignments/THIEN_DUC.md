# Phân công – Võ Thiên Đức

Branch: `feature/thien-duc-conversation`.

Phạm vi: features/conversation/, ai_tutor/, listening/, speech/; feature-specific test/assets.

Không tạo Flutter project mới. Chuẩn bị kịch bản gốc và thử speech qua feature sau khi skeleton merge. Cần package/mic permission thì gửi đề xuất cho Thành; tuyệt đối không gọi AI provider trực tiếp từ Flutter.

| ID | Task | Priority | Acceptance | Dependency |
|---|---|---|---|---|
| CV-01 | Danh sách tình huống | P0 | GET scenarios theo level, chọn scenario, loading/error. | FE-05, BE-09 |
| CV-02 | Hội thoại theo kịch bản | P0 | >=3 bước, hints, hoàn thành, endpoint complete. | CV-01, BE-09 |
| CV-03 | Chat AI UI | P0 | Chat bubbles, text input, loading/disabled, retry rõ, không giả AI. | FE-03, FE-05 |
| CV-04 | Tích hợp AI API | P0 | Create session, send message, response thật, history/timeout/429, unique clientMessageId. | CV-03, BE-10 |
| CV-05 | Speech-to-Text | P0 | SpeechService Android, xin quyền, editable transcript, stop/dispose. | FE-01, FE owner dependency approval |
| CV-06 | Text-to-Speech | P0 | TTS English, play/stop, error/unavailable fallback, tránh nghe đồng thời. | CV-05 |
| CV-07 | Luyện nghe | P0 | GET listening, play spokenText, submit choice, result; route lessonId. | CV-06, BE-06, BE-07 |
| CV-08 | Permissions & speech errors | P0 | Denied/unsupported/offline/empty transcription không crash; test thiết bị. | CV-05, CV-06 |
| CV-09 | AI nhận xét ngữ pháp | P1 | Feedback câu gốc/sửa/giải thích thật, xử lý provider lỗi. | BE-15, CV-04 |

## Gate
Đọc AGENTS.md và các docs liên quan. Bắt đầu đúng task ID, chạy test/build, báo diff và blocker. Không nhận task của thành viên khác; yêu cầu review khi sửa shared code.
