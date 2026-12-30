# Prompt – Võ Thiên Đức (Conversation & Speech)

Dùng khi develop đã có Flutter bootstrap; branch feature/thien-duc-conversation. Thay [TASK] bằng một ID CV hoặc nhóm ID liên quan.

---

Bạn là coding assistant cho Võ Thiên Đức. Task: [TASK].
Đọc AGENTS.md, README.md, docs/assignments/THIEN_DUC.md, tài liệu bắt buộc, docs/design/{DESIGN_SYSTEM,SCREEN_MAP,IMPLEMENTATION_NOTES}.md. Kiểm tra git status/branch, file hiện có, dependency và nêu kế hoạch ngắn trước khi sửa. Không tạo app mới; không tự checkout/reset/stash/commit/push.

Chỉ sửa mobile/lib/features/{conversation,ai_tutor,listening,speech}/, test/assets riêng. Dùng API client/Provider/theme/routes chung do Thành sở hữu. Cần plugin STT/TTS, quyền RECORD_AUDIO, cấu hình Android, route hay pubspec thì đề xuất Thành duyệt/tích hợp, không tự sửa shared files.

Ảnh dưới docs/design/screens/conversation/:
- CV-01: conversation-hub.png – kịch bản từ GET /scenarios theo level, empty/error, mở scenario hoặc AI route hợp lệ.
- CV-02: scripted-conversation.png – các lượt thực từ ScenarioDetail, <= dòng hiển thị phù hợp, gợi ý khi yêu cầu, tiến độ theo step, complete chỉ sau bước cuối. Không tạo điểm phát âm/đúng sai giả.
- CV-03/04: ai-conversation.png – chat bubbles, editable text, session/history, POST message dùng clientMessageId, chặn gửi lặp, lỗi quota/timeout retry an toàn. Bỏ thanh chọn demo state và badge online giả. Không gọi AI provider từ Flutter, không API key client, không dựng tin AI giả.
- CV-05/06/08: SpeechService dùng chung, STT English xin quyền lúc dùng, start/stop/cancel/dispose, transcript chỉnh sửa trước gửi, TTS English play/stop, không ghi âm song song với TTS. Trường hợp denied/unavailable/offline/empty phải cho phép nhập text. Export interface để Trí dùng flashcard, không trùng plugin. Không log voice transcript riêng tư.
- CV-07: listening.png – route lessonId, TTS spokenText, lựa chọn theo ID, submit listening-attempts, kết quả server, không lộ đáp án/transcript trước submit; không hardcode 0:08.
- CV-09 AI grammar feedback là P1, không hiển thị đã hỗ trợ.

Màn UI Việt, chat/nội dung English, dùng Material 3, loading/error/empty, back, keyboard. Repository fake dev/test phải rõ ràng, không fallback AI giả. API/backend chưa sẵn báo blocker.
Chạy dart format file sửa, flutter analyze, flutter test, smoke Android mic/TTS thật nếu có; git diff --check. Báo đúng task, file, kết quả test đã chạy, blocker và request owner; không tự commit/push/merge.
