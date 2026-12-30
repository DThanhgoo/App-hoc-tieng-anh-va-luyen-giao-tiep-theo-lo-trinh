# Bảng giao 18 màn hình
Đường dẫn ảnh tương đối từ docs/design/; nhóm account = Thành, learning = Trí, conversation = Đức. Các route dùng tên baseline và endpoint tương đối dưới /api/v1. Các screen có cùng route là trạng thái hoặc subscreen, không tự đặt route global. Task và phase theo docs/assignments.

| STT | Màn hình / ảnh | Owner – Task | Route / điều kiện | Nguồn dữ liệu / behavior |
|---|---|---|---|---|
| 01 | [Trang chủ](screens/account/home.png) | Thành FE-08 | /home | GET /me, /me/progress, /roadmap; tiếp tục bài có sẵn, link tiến độ/giao tiếp |
| 02 | [Lộ trình](screens/learning/roadmap.png) | Trí LR-03, LR-04 | /roadmap | GET /roadmap, PUT /me/learning-profile khi đổi level được xác nhận; AVAILABLE/LOCKED/COMPLETED |
| 03 | [Giao tiếp](screens/conversation/conversation-hub.png) | Đức CV-01, CV-03 | /conversation | GET /scenarios, /me; danh sách kịch bản theo level, mở chat AI |
| 04 | [Cá nhân](screens/account/profile.png) | Thành FE-09, FE-07 | /profile | GET/PATCH /me, chỉnh tên/mục tiêu, logout Firebase |
| 05 | [Đăng nhập](screens/account/login.png) | Thành FE-06, FE-07 | /login | Firebase email/password; POST /me/sync; auth gate |
| 06 | [Đăng ký](screens/account/register.png) | Thành FE-07 | /register | Firebase create user + displayName, sync profile; validate/confirm mật khẩu |
| 07 | [Quên mật khẩu](screens/account/forgot-password.png) | Thành FE-07 | /forgot-password | Firebase sendPasswordResetEmail, thành công/lỗi thật |
| 08 | [Thiết lập lộ trình](screens/learning/onboarding.png) | Trí LR-02 | /onboarding | mục tiêu 10/15/20/30 phút (đề xuất UI); PUT /me/learning-profile; chọn kiểm tra hoặc chọn level |
| 09 | [Kiểm tra đầu vào](screens/learning/placement-test.png) | Trí LR-01 | /placement | GET /placement/questions, POST /placement/attempts; question/option IDs |
| 10 | [Kết quả kiểm tra](screens/learning/placement-result.png) | Trí LR-01, LR-02 | result trong /placement | PlacementResult + PUT /me/learning-profile; đề xuất, người học xác nhận/chọn level |
| 11 | [Chi tiết bài học](screens/learning/lesson.png) | Trí LR-05, LR-06 | /lesson, lessonId | GET /lessons/{lessonId}; vocab/grammar/examples, điều hướng quiz/listening nếu có |
| 12 | [Thẻ từ vựng](screens/learning/flashcard.png) | Trí LR-05, Đức hỗ trợ TTS | subview /lesson | vocabularies từ LessonDetail; flip word → meaningVi/example; TTS dùng service chung khi sẵn sàng |
| 13 | [Luyện nghe](screens/conversation/listening.png) | Đức CV-06, CV-07 | /listening, lessonId | GET /lessons/{lessonId}/listening, TTS spokenText; POST listening-attempts |
| 14 | [Kiểm tra bài học](screens/learning/quiz.png) | Trí LR-07 | /quiz, lessonId | GET /lessons/{lessonId}/quiz; POST /lessons/{lessonId}/attempts |
| 15 | [Kết quả bài học](screens/learning/quiz-result.png) | Trí LR-07, LR-04 | result trong /quiz | QuizResult passed, lessonCompleted, unlockedLessonId; reload roadmap/progress |
| 16 | [Hội thoại kịch bản](screens/conversation/scripted-conversation.png) | Đức CV-02, CV-06 | /scenario, scenarioId | GET /scenarios/{scenarioId}; steps, hints, expectedResponses; POST /complete cuối flow |
| 17 | [Hội thoại AI](screens/conversation/ai-conversation.png) | Đức CV-03..06, CV-08 | /ai-tutor, scenarioId tùy chọn | POST /conversations; GET/POST /conversations/{sessionId}/messages; STT/TTS Android |
| 18 | [Tiến độ học tập](screens/learning/progress.png) | Trí LR-08 | /progress | GET /me/progress; roadmap hiện tại nếu tính theo unit; reload sau attempt |

## Thứ tự triển khai
- Thành: FE-01..05 bootstrap dùng chung trước; FE-06/07 auth trước Home và Profile; FE-10 tích hợp cuối.
- Trí: LR-01/02 → LR-03/04 → LR-05/06 → LR-07/08, chạy vertical slice.
- Đức: CV-01/02 cùng CV-05/06/08; CV-07 khi TTS chạy; CV-03/04 tích hợp AI thật khi API sẵn.
- Phát: BE-01..11. Ưu tiên health/Firebase/me, placement, roadmap/lesson, quiz/progress, scenario/listening, AI. Không tạo UI riêng.

P1 sau gate P0: Google sign-in, điền từ & sắp xếp câu, sổ tay từ vựng, AI sửa ngữ pháp, streak, nhắc học, bảng xếp hạng. Không có yêu cầu P1 thêm màn ở gói này. 18 thiết kế phục vụ 14 chức năng P0, không đồng nghĩa 18/21 chức năng đã code xong.
