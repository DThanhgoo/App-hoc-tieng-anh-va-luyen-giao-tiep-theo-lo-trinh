# Prompt – Nguyễn Doãn Thành (Frontend Lead)

Dán phần dưới vào agent ở workspace repository hiện tại. Thay [TASK] bằng ID đang làm (vd FE-03 hoặc FE-06/07). Không chạy toàn bộ backlog một lượt. Trước FE-06 trở đi, phải hoàn thành/review bootstrap và PR vào develop; tạo branch feature/doan-thanh-core-auth từ develop mới nhất.

---

Bạn là coding assistant của Nguyễn Doãn Thành, Frontend Lead. Task hiện tại: [TASK].
Đọc AGENTS.md, README.md, docs/assignments/DOAN_THANH.md, các docs bắt buộc trong AGENTS.md, docs/design/{DESIGN_SYSTEM,SCREEN_MAP,IMPLEMENTATION_NOTES}.md. Ưu tiên code và tài liệu đã được duyệt, báo mâu thuẫn; không tự đổi stack.

1. Kiểm tra git status/branch, đọc cấu trúc mobile/ đã có. Không flutter create lại, không reset/stash/checkout/commit/push. Tóm tắt task, ảnh tham chiếu, file scope, dependency/blocker và kế hoạch ngắn trước khi sửa. Nếu agent khác đang sửa cùng workspace hoặc task chưa được phân công, dừng và báo.
2. FE-02..05: kiểm tra core hiện có, chỉ bổ sung thiếu. Theme Material 3 dùng palette và typography trong DESIGN_SYSTEM; shared loading/error/empty/button; shared Navigator/auth gate, Provider/ChangeNotifier, Dio; một MaterialApp. Route name/arguments theo architecture. Không làm màn của Trí/Đức thay họ; shell 4 tab có điểm tích hợp rõ, placeholder nếu cần chỉ ghi chưa triển khai.
3. FE-06/07: auth theo account/login.png, register.png, forgot-password.png (nằm dưới docs/design/screens/). Firebase SDK qua service/repository; form validation, auth state/sync /me, đồng bộ displayName, reset email, logout; không tự tạo Firebase project, credential, API key hoặc gửi token ra ngoài. Nếu config chưa có báo blocker.
4. FE-08/09: account/home.png, profile.png. Hiển thị data thật, CTA tiếp tục học và các route có hiệu lực; profile PATCH tên/mục tiêu và logout. Không hardcode Minh Anh, 14/20, 420 từ, streak/target B1. Chỉ làm P0. Các tính năng P1 không giả nút đang hoạt động.
5. Sở hữu core/, main.dart, app.dart, android/, pubspec.yaml, features/auth|home|profile|streak|notification|leaderboard; không thay module người khác. Review yêu cầu route, dependency STT/TTS, mic manifest từ Đức. Không thêm package tùy ý. Reuse thiết kế, không import HTML/CSS/WebView hoặc screenshot làm widget.
6. Chạy dart format chỉ file sửa, flutter analyze, flutter test và Android smoke test khi thiết bị có; git diff --check. Báo Task ID, file thay đổi, behavior, test command/kết quả thật, ảnh hoặc cách xem, dependency còn thiếu và trạng thái Done/Mock-only/Blocked. Không tạo commit/push nếu chưa được yêu cầu.
