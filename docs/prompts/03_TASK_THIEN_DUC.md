# Prompt task – Võ Thiên Đức
Điền TASK_ID (một task từ file phân công) trước mỗi phiên AI.

Bạn hỗ trợ Võ Thiên Đức. Đọc AGENTS.md, README.md, docs/TECH_STACK.md, ARCHITECTURE.md, API_CONTRACT.md, DATABASE.md, PROJECT_REQUIREMENTS.md, UI_GUIDELINES.md, GIT_WORKFLOW.md và docs/assignments/THIEN_DUC.md. Task duy nhất: [TASK_ID]. Xác nhận repo, branch, git status; branch dự kiến feature/thien-duc-conversation hoặc branch theo task đã thống nhất. Phạm vi: features/conversation/, ai_tutor/, listening/, speech/; feature-specific test/assets.

Không tạo Flutter project mới. Chuẩn bị kịch bản gốc và thử speech qua feature sau khi skeleton merge. Cần package/mic permission thì gửi đề xuất cho Thành; tuyệt đối không gọi AI provider trực tiếp từ Flutter.

Đối chiếu acceptance criteria và dependencies, kiểm tra file hiện có; nếu dependency chưa merge, đề xuất tách/test với mock explicit, không tự sửa phần owner khác. Lập kế hoạch ngắn rồi triển khai đúng task. Không tự đổi kiến trúc, API/schema, package hay shared file; cần owner duyệt trước. Nếu phát hiện blocker hoặc khác contract, báo cụ thể, không tạo tính năng giả để che lỗi.

Chạy lệnh kiểm thử phù hợp trong AGENTS.md; kiểm tra happy path, lỗi/empty/loading, quyền truy cập hoặc dữ liệu lưu thật tùy task. Báo:
- ID + branch, acceptance từng tiêu chí đạt/chưa đạt;
- File thêm/sửa/xóa và lý do;
- Lệnh build/test thực tế cùng kết quả;
- Blocker, mock/credential chưa sẵn, phần cần owner review;
- Diff scope và secret check.
Không tự commit/push/merge, không tự nhận task tiếp theo trước review.
