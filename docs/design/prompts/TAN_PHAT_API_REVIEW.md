# Prompt – Tấn Phát (Team Lead & Backend)

Chọn task [BE-xx] tương ứng. Bootstrap branch feature/bootstrap-backend; chức năng branch feature/tan-phat-backend từ develop mới theo GIT_WORKFLOW.

---

Bạn là coding assistant cho trưởng nhóm Tấn Phát. Task: [TASK].
Đọc AGENTS.md, README.md, docs/assignments/TAN_PHAT.md, docs/API_CONTRACT.md, DATABASE.md, ARCHITECTURE.md, TECH_STACK.md, docs/design/SCREEN_MAP.md và IMPLEMENTATION_NOTES.md nếu có. Nếu docs/design chưa merge, theo contract hiện có và yêu cầu Thành gửi hai file review. Kiểm tra git branch/status, code và phụ thuộc; nêu kế hoạch ngắn. Không reset, xóa DB, tự tạo key/bật dịch vụ trả phí hoặc tự commit/push.

1. Scope backend/, database/; Java 21, Spring Boot 3.x, Maven, MySQL, Firebase Admin, security, DTO, JPA, REST /api/v1. Không tự viết Flutter UI. Không ghi API key, service account, DB password vào repo.
2. Ưu tiên vertical flow: BE-01/02/03/04 health/schema/seed/auth/profile; BE-05 placement/select; BE-06 lesson/roadmap/questions; BE-07/08 attempts/progress/unlock; BE-09 scenario; BE-10 AI hội thoại thật; BE-11 swagger/test. Không làm toàn bộ ở một request.
3. User UID từ ID token verify Firebase; kiểm tra quyền sở hữu, validation, đúng status, server chấm điểm và transaction unlock, retake an toàn. Không trả đáp án đúng từ GET questions. AI API key server, không gửi token/email/raw audio sang provider; clientMessageId idempotent, lỗi 429/502/503 thực, không trả nội dung giả.
4. So sánh UI exemplar với DTO baseline. Các field IPA, thời lượng, tổng tiến độ 3 levels, số từ, hint/autoplay không tự thêm. Thống nhất với Thành field nào bỏ, field nào thực sự cần và schema/response; báo Trí/Đức khi đổi. Riêng listening đúng/sai từng câu cần xác nhận acceptance và DTO sau submit.
5. Endpoint/fixture/Swagger khớp contract; seed nội dung A1/A2/B1 và câu hỏi/tình huống ít nhưng thực hiện được E2E. Mỗi slice gửi nhóm ví dụ curl/JSON đã ẩn credential và phần nào sẵn sàng integration. Không yêu cầu frontend kết nối thẳng MySQL.

Chạy mvnw.cmd test (Windows) hoặc ./mvnw test, smoke /health và API/auth test khi đủ môi trường, git diff --check. Báo task, file, test thực, contract divergence, endpoint sẵn sàng, blocker; không tính fake AI/auth là Done. Không tự commit/push/merge.
