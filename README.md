# EnglishLearningApp – PM Starter v1.0

**Dự án CMP177 – Lập trình trên thiết bị di động.** Android, học tiếng Anh và luyện giao tiếp theo lộ trình A1–B1. Mục tiêu: 14/21 chức năng P0 hoạt động trước Chủ nhật 03/01/2027; không phải chỉ có 14 màn hình.

Đây là bộ tài liệu khởi động, **chưa phải source Flutter/Java đã chạy**, chưa tạo repository hoặc Jira. Tên EnglishLearningApp là tên tạm. API, schema, UI guideline là baseline đề xuất để team review trước khi code; các thay đổi phải cập nhật tài liệu và được duyệt.

## Thành viên
- Tấn Phát: trưởng nhóm, Backend; chủ sở hữu backend/ và database/.
- Nguyễn Doãn Thành: Frontend Lead, khởi tạo Flutter, core/auth/home/profile, tích hợp.
- Nguyễn Cao Trí: Learning & Roadmap.
- Võ Thiên Đức: Conversation & AI, Listening, speech.
- ChatGPT: PM hỗ trợ lập kế hoạch, quy chuẩn và review.

## Bắt đầu theo thứ tự
1. Thành tạo repo GitHub (hoặc mở repo đã được nhóm tạo), đưa toàn bộ nội dung ZIP vào thư mục gốc repo; giữ repo riêng tư trong khi phát triển nếu muốn, công khai theo yêu cầu khi bàn giao và sau khi quét secrets.
2. Thành + Tấn Phát cùng duyệt docs/API_CONTRACT.md và docs/DATABASE.md; thống nhất route, package ID Android, Firebase project, phiên bản SDK.
3. Thành mở docs/prompts/01_THANH_BOOTSTRAP.md và chạy trên coding agent trong VS Code. Phát song song dùng docs/prompts/02_PHAT_BOOTSTRAP.md.
4. Kiểm tra hai project khởi chạy, merge bootstrap vào develop. Trí và Đức chuẩn bị dữ liệu nội dung/kịch bản trước, chỉ tạo branch code module từ develop sau cổng này.
5. Mỗi người đọc AGENTS.md, file phân công và dùng đúng prompt task theo vai trò. Mỗi lần làm một task nhỏ, commit/PR sau khi review.
6. Chiều 02/01: khóa phạm vi, test luồng tích hợp trên Android, xuất APK; ghi rõ blocker và chức năng chưa hoàn thành.

## Bộ tài liệu
- AGENTS.md: quy tắc AI/nhóm.
- docs/PROJECT_REQUIREMENTS.md: 21 chức năng, tiêu chí P0/P1.
- docs/TECH_STACK.md: công nghệ.
- docs/ARCHITECTURE.md: ranh giới module, luồng dữ liệu.
- docs/API_CONTRACT.md: baseline API v0.1.
- docs/DATABASE.md: mô hình dữ liệu đề xuất.
- docs/UI_GUIDELINES.md: giao diện thống nhất.
- docs/GIT_WORKFLOW.md: branch, review, tích hợp.
- docs/SPRINT_PLAN.md: tiến độ và checklist.
- docs/assignments/: nhiệm vụ và phạm vi từng thành viên.
- docs/prompts/: prompt khởi động, thực hiện và review.
- docs/JIRA_BACKLOG.csv: backlog để phân công/nhập Jira (cần map account assignee và priority theo instance Jira).
- database/README.md: cách triển khai schema sau khi review.

Nguồn đối chiếu môn học: thư mục bài giảng CMP177, ThS. Bùi Phú Khuyên:
https://drive.google.com/drive/folders/11w6FFCWgCsZVkApaNhaDGWXEk-R8zlBi
Bài 4, Bài 5, Bài 6 (P1/P2), Bài 7 và tài liệu yêu cầu nộp báo cáo cuối kỳ.
