# Bàn giao Learning • Nguyễn Cao Trí • 02/01/2027

[PR #6](https://github.com/DThanhgoo/App-hoc-tieng-anh-va-luyen-giao-tiep-theo-lo-trinh/pull/6) từ feature/cao-tri-learning vào develop. Đã yêu cầu DThanhgoo (Nguyễn Doãn Thành) review. Không tự merge PR.

Đã tích hợp develop f385dcf bằng d31604c, không xung đột. Commit Flutter 95c106f. Tại mốc bàn giao code và dữ liệu trước commit báo cáo, SHA local và remote cùng là 2aad407625913a6b9358d264df4f11f595f6b794. SHA mới nhất xem tab Commits của PR.

## Trạng thái nghiệm thu

Các file dưới đây nằm trong mobile/lib/features. P0 đã có frontend và kiểm thử độc lập, chưa nghiệm thu trên hệ thống thật.

| ID | Trạng thái | Hành vi và file | Chờ tích hợp |
|---|---|---|---|
| LR-01 | PARTIAL | onboarding/views/placement_screen.dart và quiz/views/quiz_screen.dart yêu cầu đúng 20 câu, giữ lựa chọn, chặn nộp thiếu/trùng, nhận đề xuất | GET /placement/questions, POST /placement/attempts |
| LR-02 | PARTIAL | onboarding/views/onboarding_screen.dart dùng AuthViewModel, PLACEMENT hoặc SELF_SELECTED, mục tiêu phút/ngày. Test FirebaseAuthRepository với API giả | PUT /me/learning-profile, kiểm tra AuthGate sau đăng nhập lại |
| LR-03 | PARTIAL | roadmap/views/roadmap_screen.dart sắp xếp chương và bài, hiển thị trạng thái, thử lại | GET /roadmap |
| LR-04 | PARTIAL | Chặn LOCKED, tải lại khi quay về, test 403 và bài mở sau quiz | Kiểm tra quyền server và học lại không giảm tiến độ |
| LR-05 | PARTIAL | vocabulary/views/flashcards.dart lật thẻ, trước/sau, trống, nghe từ en-US, dừng, báo lỗi, thu hồi controller | GET /lessons/{lessonId}, kiểm tra loa Android thật |
| LR-06 | PARTIAL | lesson/views/lesson_screen.dart hiển thị từ và mẫu câu. AppRoutes.listening nhận LessonRouteArgs khi hasListening. Test ID 1 và 37 | LessonDetail và dữ liệu listening thật |
| LR-07 | PARTIAL | quiz/models/question.dart, quiz/viewmodels/quiz_view_model.dart và màn quiz gửi ID đáp án, dùng kết quả server, tải lại progress | GET /lessons/{lessonId}/quiz, POST /lessons/{lessonId}/attempts |
| LR-08 | PARTIAL | progress/views/progress_screen.dart xử lý tổng 0, hiển thị % server, đếm theo chương khi có roadmap cùng level | GET /me/progress và kiểm tra dữ liệu sau khi mở lại |
| LR-09 | BLOCKED | Điền từ chưa triển khai | P0 và contract nhập chữ |
| LR-10 | BLOCKED | Sắp xếp câu chưa triển khai | P0 và contract thứ tự |
| LR-11 | BLOCKED | Sổ tay chưa triển khai | P0 và BE-12 |

Các file hỗ trợ trong roadmap gồm models/learning_models.dart, repositories/learning_repository.dart, viewmodels/load_view_model.dart và views/learning_page.dart. Test tại mobile/test/learning/learning_test.dart. Không sửa core, auth, speech, Android, pubspec, backend, V1/V2 hoặc test của Thành và Đức.

## Dữ liệu bàn giao Phát

[Quy trình](cao_tri_vocabulary/README.md) và [kết quả QA](cao_tri_vocabulary/DATA_QA.md). CSV final có 4.978 dòng hợp lệ về cấu trúc, 0 trùng ID và 0 trùng từ + POS + ví dụ. A1 400, A2 797, B1 1.394, B2 2.387 ngoài phạm vi. Cả hai cột dịch thiếu ở 4.978 dòng. Rà soát 63 từ, thêm 63 nghĩa, 63 câu mới và 63 bản dịch câu, sửa 9 nhãn từ loại. Còn 2.528 dòng trong phạm vi chưa duyệt. Không nhập MySQL.

- vocabulary_demo_reviewed.csv và .json là cùng 60 từ mới, 20 mỗi cấp, 10 mỗi bài. lesson_mapping.csv là đề xuất. Chỉ dùng một định dạng. ID nguồn không thay ID số của DB.
- demo.psv, prepare.py và test_prepare.py dùng cho bộ mới. check_seed.py, seed_mapping.csv, seed_reviewed.csv và needs_review.csv dùng cho V2. Giữ bản chuẩn hóa đầy đủ, IPA và đường dẫn audio ngoài Git.
- Phát kiểm tra các từ đã có trước khi tạo migration mới. Bài 4 cần xem lại intersection (giao lộ) và nearby (ở gần đây). Xác nhận 8 API trong bảng, kiểm tra bài 1, quyền truy cập, kết quả quiz, mở khóa và lưu DB.

## Kiểm tra và bàn giao Thành

- Flutter 3.50.1 / Dart 3.14.0. flutter pub get, dart format 3 file Dart, flutter analyze sạch, flutter test -r expanded đạt 92/92. flutter build apk --debug thành công, có cảnh báo Kotlin của plugin. Bốn test Python đạt. Đã rà soát phạm vi, mẫu bí mật và git diff --check.
- Android 17 API 37 emulator-5554 cài APK và hiện màn đăng nhập có Google. Không dùng tài khoản thật. TTS dùng resolveSpeechService và SpeechController của Đức, test với MockSpeechService và trường hợp thiếu engine. Đã kiểm tra dừng thủ công, khi đổi thẻ, xuống nền và dispose bằng widget test. Chưa xác nhận âm thanh thực tế.
- E2E BLOCKED tại f385dcf. Chỉ có HealthController và UserProfileController trong backend develop. Không kết nối được localhost:8080/api/v1/health. Chưa kiểm chứng Firebase → Spring Boot → MySQL. Không tự chuyển API lỗi sang mock.
- Thành giữ FirebaseAuthRepository, ApiClient và AndroidSpeechService đã đăng ký. Khi backend sẵn sàng, kiểm tra đăng nhập mới → chọn trình độ → bài học → nghe → quiz → refresh Home/roadmap/progress → đăng nhập lại. Đức hỗ trợ kiểm tra giọng tiếng Anh và xử lý thiết bị thiếu engine.
