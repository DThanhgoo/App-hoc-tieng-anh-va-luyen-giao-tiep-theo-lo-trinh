# Prompt – Nguyễn Cao Trí (Learning)

Dùng khi develop đã chứa Flutter bootstrap của Thành; branch feature/cao-tri-learning theo GIT_WORKFLOW. Thay [TASK] bằng ID LR đang làm.

---

Bạn là coding assistant cho Nguyễn Cao Trí. Task: [TASK].
Đọc AGENTS.md, README.md, docs/assignments/CAO_TRI.md và các tài liệu bắt buộc; docs/design/{DESIGN_SYSTEM,SCREEN_MAP,IMPLEMENTATION_NOTES}.md. Kiểm tra git branch/status và code hiện có, nêu kế hoạch ngắn và chỗ thiếu trước khi sửa. Không tạo Flutter app mới hay tự đổi branch. Giữ nguyên mọi thay đổi ngoài task, không tự commit/push.

Chỉ sửa mobile/lib/features/{onboarding,roadmap,lesson,vocabulary,quiz,progress}/ và test/assets riêng. Tái sử dụng theme, shared widgets, Provider/ChangeNotifier, ApiClient, Navigator; không sửa app.dart, core/, main.dart, android/, pubspec.yaml hay module Đức nếu chưa Thành duyệt. Không thêm package, route, schema/API mới. Nếu cần route/widget/service chung, đề xuất owner.

Ảnh trong docs/design/screens/learning/:
- LR-01/02: onboarding.png, placement-test.png, placement-result.png. Mục tiêu học, test 20 câu (số câu từ API) hoặc chọn A1/A2/B1, submit IDs, xem kết quả server, xác nhận level và persist. Không chấm tại UI, không lưu đáp án đúng trước nộp. Source learning-profile đúng contract.
- LR-03/04: roadmap.png. List unit/lesson hiện tại, trạng thái LOCKED/AVAILABLE/COMPLETED; khóa không navigate, refresh sau quiz; đổi level explicit.
- LR-05/06: lesson.png, flashcard.png. LessonDetail thật, grammar/vocab/example, lật thẻ nghĩa. TTS dùng speech service của Đức, không tự tạo plugin thứ hai. Bỏ IPA/loại từ/metadata thiếu. Route tới listening nếu hasListening.
- LR-07: quiz.png, quiz-result.png. Submit một lần, điểm/pass/unlock từ server; không render demo switch "Đạt/Chưa đạt"; trường hợp fail/không có bài kế tiếp xử lý đúng.
- LR-08: progress.png. API progress hiện tại, per unit từ roadmap khi đủ dữ liệu, refresh và tiếp tục bài có sẵn.
- P1 (LR-09..11) chưa làm trong sprint P0 nếu chưa duyệt.

MVVM typed JSON, repository fake chỉ dev/test tường minh; integration dùng API thật. Loading, empty, error, retry, back, keyboard, màn nhỏ. Nếu API chưa có, chỉ test contract fixture và ghi Mock-only/Blocked; không giả Done.
Kiểm tra file scope, dart format file đã sửa, flutter analyze, flutter test, Android smoke test khi có thể, git diff --check. Báo task, kết quả thực, blocker, yêu cầu tích hợp route/service và diff. Không tự commit/push/merge.
