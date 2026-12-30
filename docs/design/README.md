# English Roadmap – UI handoff

Bộ tham chiếu giao diện cho đồ án Android Flutter/Dart, giai đoạn 1 trước Chủ Nhật 03/01/2027. Gồm 18 PNG gốc xuất từ Google Stitch, quy chuẩn giao diện, bảng giao màn hình, ghi chú điều chỉnh và prompt triển khai theo thành viên. Không phải mã Flutter, không phải APK, không chứa HTML/React cần chạy.

## Cách dùng
1. Giải nén ZIP vào **gốc repository hiện có**, nơi có AGENTS.md, README.md, docs/ và mobile/. ZIP chỉ thêm docs/design/, không thay các file dự án khác. Nếu thư mục này đã tồn tại, xem diff trước khi ghi đè.
2. Đọc DESIGN_SYSTEM.md, SCREEN_MAP.md, IMPLEMENTATION_NOTES.md cùng docs/UI_GUIDELINES.md và các tài liệu gốc trong AGENTS.md.
3. Thành kiểm tra FE-01..05 của branch feature/bootstrap-flutter. Mỗi lần chỉ một agent sửa cùng workspace. Đảm bảo theme, route, network, provider có một bản dùng chung; sau đó review, commit docs/design riêng và PR bootstrap vào develop theo Git workflow. Không đưa code nửa chừng vào develop.
4. Trí/Đức clone hoặc cập nhật develop **sau khi bootstrap được merge**, làm branch đúng như docs/assignments. Trong lúc chờ, đọc ảnh, chuẩn bị nội dung/fixtures. Phát có thể làm backend song song.
5. Mỗi người mở prompt tương ứng trong prompts/ và đưa cho coding agent ở repo gốc. Chỉ chọn **một task hoặc nhóm task liền kề** mỗi lượt, không yêu cầu agent build 18 màn hình cùng lúc. Agent đọc ảnh PNG liên quan bằng khả năng xem ảnh của nó; nếu không hỗ trợ, cung cấp ảnh trực tiếp và dùng SCREEN_MAP.
6. Sau đó chạy test và PR riêng. Thành kiểm tra tích hợp Android. P0 phải dùng dữ liệu thật hoặc ghi blocker rõ, không tính mock là sản phẩm hoàn thành.

## Tài liệu và nguồn ưu tiên
- AGENTS.md, docs/PROJECT_REQUIREMENTS.md, TECH_STACK.md, ARCHITECTURE.md, API_CONTRACT.md, DATABASE.md, UI_GUIDELINES.md, GIT_WORKFLOW.md, assignments/ và sprint plan vẫn là baseline.
- Thư mục này bổ sung tham chiếu hình ảnh, không thay contract hoặc mở rộng phạm vi. Bất đồng: dừng phần bất đồng, báo Thành/Phát duyệt. API fields phải theo contract đã được duyệt, không tự thêm chỉ vì ảnh có dữ liệu.
- 18 ảnh là nguyên bản từ hai ZIP Stitch, chưa sửa màu, nội dung hoặc bố cục. Chúng có dữ liệu mẫu và trạng thái demo, không phải bằng chứng chức năng chạy.
- Các tên mục, kích thước và UI component chi tiết bên dưới là đề xuất của PM, Thành xác nhận trước khi freeze theme. Không thay cấu trúc đã được bootstrap nếu đã có tương đương.
