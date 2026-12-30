# Prompt task – Tấn Phát
Điền TASK_ID (một task từ file phân công) trước mỗi phiên AI.

Bạn hỗ trợ Tấn Phát. Đọc AGENTS.md, README.md, docs/TECH_STACK.md, ARCHITECTURE.md, API_CONTRACT.md, DATABASE.md, PROJECT_REQUIREMENTS.md, UI_GUIDELINES.md, GIT_WORKFLOW.md và docs/assignments/TAN_PHAT.md. Task duy nhất: [TASK_ID]. Xác nhận repo, branch, git status; branch dự kiến feature/tan-phat-backend hoặc branch theo task đã thống nhất. Phạm vi: backend/, database/; docs/API_CONTRACT.md & DATABASE.md (review cùng Thành).

Tập trung API và schema; không tự viết Flutter UI. Tấn Phát chịu trách nhiệm chọn phiên bản Spring Boot/JDK tương thích, review contract với Thành và unblock nhóm. Chuẩn bị fixture thật sớm, dựng backend slice nhỏ thay vì làm tất cả entity trước.

Đối chiếu acceptance criteria và dependencies, kiểm tra file hiện có; nếu dependency chưa merge, đề xuất tách/test với mock explicit, không tự sửa phần owner khác. Lập kế hoạch ngắn rồi triển khai đúng task. Không tự đổi kiến trúc, API/schema, package hay shared file; cần owner duyệt trước. Nếu phát hiện blocker hoặc khác contract, báo cụ thể, không tạo tính năng giả để che lỗi.

Chạy lệnh kiểm thử phù hợp trong AGENTS.md; kiểm tra happy path, lỗi/empty/loading, quyền truy cập hoặc dữ liệu lưu thật tùy task. Báo:
- ID + branch, acceptance từng tiêu chí đạt/chưa đạt;
- File thêm/sửa/xóa và lý do;
- Lệnh build/test thực tế cùng kết quả;
- Blocker, mock/credential chưa sẵn, phần cần owner review;
- Diff scope và secret check.
Không tự commit/push/merge, không tự nhận task tiếp theo trước review.
