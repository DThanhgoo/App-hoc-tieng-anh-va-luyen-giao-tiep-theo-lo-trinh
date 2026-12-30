# AGENTS.md – Quy chuẩn duy nhất cho AI Coding Agent

## 1. Mục tiêu và tài liệu bắt buộc
Đồ án CMP177, Android Flutter/Dart, Java Spring Boot + MySQL, Firebase Auth/FCM; học A1–B1, có cả hội thoại kịch bản và AI. Deadline giai đoạn 1: trước 03/01/2027. Đọc README.md, docs/PROJECT_REQUIREMENTS.md, TECH_STACK.md, ARCHITECTURE.md, API_CONTRACT.md, DATABASE.md, UI_GUIDELINES.md, GIT_WORKFLOW.md và docs/assignments/<vai trò>.md trước khi sửa code. Nếu tài liệu mâu thuẫn, dừng phần mâu thuẫn, báo người dùng và chủ sở hữu; không tự suy diễn. Không coi đề xuất baseline là đã được nghiệm thu.

## 2. Quy trình mỗi task
- Xác nhận tên thành viên, ID task, branch, git status, file cần sửa, dependency và acceptance criteria. Không tự checkout branch khác, xóa/stash thay đổi chưa rõ nguồn gốc, reset --hard hoặc force push.
- Đọc code hiện có, đề xuất kế hoạch ngắn, chỉ sửa đúng phạm vi. Giữ các thay đổi chưa commit của người khác.
- Tái sử dụng core/shared service, route name, theme, API client; không tạo bản thứ hai.
- Không tăng phạm vi, không tự chọn framework, package, cấu trúc, đồng bộ dữ liệu hay API mới. Nếu cần thay đổi shared file, gửi đề xuất cho chủ sở hữu, chỉ sửa khi được duyệt.
- Không chỉnh interface/DTO/schema ngầm. Mọi thay đổi contract phải được Phát và Thành duyệt; cập nhật docs trước hoặc cùng PR, thông báo Trí/Đức nếu ảnh hưởng.
- Không sửa bài tập ngoài task, không format toàn repo, không tự commit/push/merge nếu người dùng chưa yêu cầu.
- Không dùng mock để lừa UI hoặc báo Done. Mock chỉ dành development/test có cấu hình tường minh; chế độ tích hợp phải dùng API thật và hiển thị trạng thái lỗi/trống/loading.
- Không ghi credentials, Firebase ID token, nội dung riêng tư/voice transcript vào log; không commit .env, service account JSON, API key, DB password, keystore. Không vô hiệu hóa TLS, auth hay validation để vượt lỗi.
- Không tạo API key hoặc bật dịch vụ trả phí mà chưa có người dùng đồng ý.

## 3. Frontend
Flutter Android, Dart, Material 3, MVVM feature-first, Provider/ChangeNotifier, Dio, Navigator, SharedPreferences, Firebase SDK. UI tiếng Việt; nội dung tiếng Anh. Model JSON typed; Views không gọi Dio/Firebase trực tiếp (qua repository/service). ViewModel quản lý loading/error/content; dispose tài nguyên và stream khi phù hợp, không lạm dụng setState cho state chia sẻ. Không lưu ID token thủ công trong SharedPreferences; dùng Firebase SDK.
Đức sở hữu phần speech/listening/conversation; Thành duyệt file dùng chung và đăng ký route; Trí sử dụng contract để gọi module, không sao chép speech plugin.
Mỗi màn hình xử lý lỗi mạng, dữ liệu trống, loading, điều hướng quay lại; không khóa ứng dụng khi mic/quyền mạng bị từ chối.

## 4. Backend
Java 21, Spring Boot 3.x, Maven, Spring MVC, Spring Data JPA, MySQL, Spring Security, Firebase Admin. Controller -> Service -> Repository; DTO riêng; Jakarta Validation. API /api/v1, JSON, mã HTTP thực. Verify Firebase ID token trên server và lấy UID từ token, kiểm tra quyền sở hữu dữ liệu. Không tin UID, điểm hay tier do client gửi. Server chấm quiz/placement, mở khóa tiến độ theo quy tắc. AI key chỉ server; không gửi dữ liệu cá nhân không cần thiết sang provider. FCM token gắn user đang xác thực; không làm lộ token. Không tạo bảng/đổi schema ngoài phần được duyệt. Không dùng ddl-auto=create-drop/update tùy tiện.

## 5. Ranh giới sở hữu
- Tấn Phát: backend/, database/; duyệt database/API.
- Nguyễn Doãn Thành: mobile/lib/core/, main.dart, app.dart, pubspec.yaml, android/, auth/home/profile/streak/notification/leaderboard; duyệt theme, routes, provider registration, dependency, shared integration.
- Nguyễn Cao Trí: mobile/lib/features/onboarding/, roadmap/, lesson/, vocabulary/, quiz/, progress/.
- Võ Thiên Đức: mobile/lib/features/conversation/, ai_tutor/, listening/, mobile/lib/features/speech/; Android manifest, pubspec, navigation phải yêu cầu Thành tích hợp.
- Test/assets thuộc feature tương ứng, đặt tên rõ; không ghi đè test/assets người khác.
- docs/ do cả nhóm góp ý qua PR, Phát/Thành xác nhận nội dung ảnh hưởng toàn hệ thống.

## 6. Definition of Done
- Acceptance criteria task đạt, build pass. Frontend: dart format trên file đã sửa, flutter analyze, flutter test, kiểm thử màn hình/Android khi có thể. Backend: ./mvnw test (Windows mvnw.cmd test hoặc mvn test), test API lỗi/đúng quyền và happy path. git diff --check.
- Chức năng kết nối Backend dùng endpoint thật, lỗi 401/403/409/5xx không làm app crash, dữ liệu lưu đúng; không đánh dấu Done nếu chỉ có mock. Nếu môi trường/credential chưa có, báo chưa kiểm thử và không giả kết quả.
- Không commit/push nếu có lỗi chưa hiểu. Review diff phạm vi, secret scan, test evidence.
- Báo tóm tắt: Task ID, branch, file sửa, behavior, kết quả lệnh/test thực tế, blocker/tồn đọng, thay đổi cần owner duyệt. Không nói test pass nếu chưa chạy.
