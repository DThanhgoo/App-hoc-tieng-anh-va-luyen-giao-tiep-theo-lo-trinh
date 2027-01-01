# Bàn giao Learning • Nguyễn Cao Trí • 02/01/2027

Nhánh local caotri theo yêu cầu Trí, nền origin/develop tại b2947d8. Tài liệu nhóm dùng feature/cao-tri-learning. Chưa đổi tên, commit, push hoặc mở PR. Mục tiêu demo trước 03/01. Không sửa file dùng chung.

## Phạm vi và nghiệm thu

Các đường dẫn dưới đây tính từ mobile/lib/features. Đã thay 6 màn khung trong views, bổ sung model, repository, ViewModel và widget trong phạm vi Learning. Không xóa file.

| Task | Trạng thái | File và bằng chứng | Còn thiếu |
|---|---|---|---|
| LR-01 | PARTIAL | onboarding/views/placement_screen.dart và quiz/views/quiz_screen.dart dùng chung, kiểm thử đủ 20 câu, nhận đề xuất, từ chối 19 câu | GET /placement/questions và POST /placement/attempts thật |
| LR-02 | PARTIAL | onboarding/views/onboarding_screen.dart, kiểm thử chọn mục tiêu và hai nguồn, lưu thất bại, thử lại | PUT /me/learning-profile thật và đăng nhập lại |
| LR-03 | PARTIAL | roadmap/views/roadmap_screen.dart, sắp xếp chương và bài, chọn bài tiếp | GET /roadmap thật |
| LR-04 | PARTIAL | Không mở LOCKED, tải lại khi quay về, test 403 và mở bài sau quiz | Kiểm tra phân quyền và học lại trên DB |
| LR-05 | PARTIAL | vocabulary/views/flashcards.dart, test lật thẻ, trước/sau, dấu Việt, danh sách rỗng | TTS và từ vựng thật |
| LR-06 | PARTIAL | lesson/views/lesson_screen.dart, từ, ngữ pháp, ví dụ, chuyển luyện nghe với ID đúng | GET /lessons/{lessonId}, nội dung luyện nghe của Đức |
| LR-07 | PARTIAL | quiz/models/question.dart, quiz/viewmodels/quiz_view_model.dart và quiz/views/quiz_screen.dart, test chặn nộp trùng, pass/fail, nextId null | GET /lessons/{lessonId}/quiz và POST /lessons/{lessonId}/attempts thật |
| LR-08 | PARTIAL | progress/views/progress_screen.dart, test tổng 0, tải lại, phần trăm sau quiz | GET /me/progress thật, kiểm tra sau đăng nhập |
| LR-09 | BLOCKED | Điền từ chưa triển khai | Chờ P0 và contract câu trả lời |
| LR-10 | BLOCKED | Sắp xếp câu chưa triển khai | Chờ P0 và contract thứ tự |
| LR-11 | NOT STARTED | Sổ tay chưa triển khai | Chờ P0 và BE-12 |

Các màn tái sử dụng roadmap/models/learning_models.dart, roadmap/repositories/learning_repository.dart, roadmap/viewmodels/load_view_model.dart và roadmap/views/learning_page.dart để đọc JSON, gọi ApiClient, tải lại và báo lỗi. Không tự tính điểm hay mở khóa.

## Kiểm tra

- Flutter 3.50.1, Dart 3.14.0 riêng vì SDK mặc định Dart 3.14.2 vượt giới hạn pubspec. flutter pub get thành công. dart format 14 file Dart. flutter analyze --no-pub không báo lỗi. flutter test --no-pub -r expanded đạt 38/38, gồm 9 test mới ở mobile/test/learning/learning_test.dart với FakeApi và FakeAuth, màn 350 × 720. flutter build apk --debug --no-pub thành công.
- PASS trên Android 17 API 37 emulator-5554 với StubAuthRepository. Cài và mở APK, đăng nhập dùng thử, chọn A1, mở kiểm tra đầu vào khi offline, thấy lỗi và nút thử lại, quay về xác nhận A1, Home hiện A1 và 15 phút/ngày. Ảnh onboarding lưu riêng ngoài Git.
- BLOCKED tích hợp thật. Health localhost:8080/api/v1/health không phản hồi trong 3 giây. Chưa kiểm tra Firebase/MySQL, lưu lại sau restart, 20 câu thật, unlock thật, phát âm và luyện nghe thật. Đăng nhập thử chỉ giữ dữ liệu trong bộ nhớ.
- Kiểm tra git diff --check, danh sách file kể cả untracked, quét mẫu bí mật trước bàn giao. Không đóng gói SDK, APK hay thông tin tài khoản.

## Tích hợp cho nhóm

**Phát** — develop mới có HealthController và UserProfileController. Nhánh backend riêng có LearningController cho hồ sơ học, roadmap, bài học và tiến độ. Cần tích hợp và xác nhận cả placement và quiz theo docs/API_CONTRACT.md. Kiểm tra lessonId của bài khóa trả 403 và lần làm lại không làm mất tiến độ.

Nguồn Drive mới không trả về tệp nào, số liệu và quyền UNKNOWN. Dùng seed V2 hiện có, 30 dòng có nghĩa, không thiếu hay trùng, đối chiếu SQL 6 bài, rà soát 30, 28 dùng thử chờ nhóm duyệt, 2 cần sửa nghĩa, 0 dịch mới. Số đã nhập DB thật chưa biết. Xem [quy trình](cao_tri_vocabulary/README.md), [QA](cao_tri_vocabulary/DATA_QA.md) và ba CSV trong cùng thư mục. Không nhập trùng. Chỉ Phát thực hiện migration khi được duyệt.

**Thành** — giữ ApiClient, AuthViewModel.updateLearningProfile, AuthGate và các route hiện có. Cần thay stub bằng auth thật, kiểm tra source và dailyGoalMinutes được PUT, đồng bộ Home sau quiz. Phần Learning tạo ViewModel theo màn, không cần đăng ký thêm route cho thẻ hay kết quả. Xác nhận tên nhánh trước PR.

**Đức** — develop chưa có speech/ hoặc tài liệu bàn giao speech. Khi merge cần kiểm tra chữ ký thực, dùng controller chung tại Flashcards, phát word hiện tại, dừng trước khi đổi thẻ, khi nền, đóng sheet và dispose. Báo lỗi nếu thiếu engine. Luyện nghe dùng AppRoutes.listening với LessonRouteArgs khi hasListening.

Tài liệu ôn riêng của Trí nằm ở [CAO_TRI_VAN_DAP.md](CAO_TRI_VAN_DAP.md).
