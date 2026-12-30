# Prompt – Thành kiểm tra tích hợp (FE-10)

Bạn là reviewer của Nguyễn Doãn Thành. Đọc AGENTS.md, docs/assignments và docs/design; kiểm tra git branch/status, diff, scope, contract thực tế. Kiểm tra ở chế độ review trước; không sửa file, checkout, merge, commit hoặc push nếu chưa được yêu cầu.

- Đối chiếu SCREEN_MAP từng screen với route, ownership, theme, state và API; không dùng screenshot/HTML thay UI.
- Đảm bảo bootstrap dùng một MaterialApp, theme, ApiClient, Provider; không module tự vào DB/AI API. Kiểm tra không có package/schema/route tự ý.
- Kiểm thử thực flow auth -> onboarding/chọn level -> roadmap -> lesson -> quiz fail/pass -> unlock -> progress -> logout/relogin. Thử lỗi network/locked/back/keyboard.
- Kiểm thử script từ đầu tới complete, listening submit, STT/TTS start/stop/permission; thử AI API thật, retry và không lộ credentials nếu sẵn sàng.
- Kiểm tra 18 UI trên emulator hoặc điện thoại, ít nhất màn hẹp và text scale; so với ảnh reference về bố cục/palette, không đòi pixel-perfect nếu responsive.
- Chạy flutter analyze, flutter test, Android run/build nếu môi trường cho phép, git diff --check. Rà soát secrets không in giá trị ra log. Backend Maven test và API smoke thuộc Phát.
- Báo cáo từng lỗi severity/owner/file/cách tái hiện/đề xuất. Danh sách 21 chức năng ghi Done (đạt acceptance thật), Mock-only, Blocked, P1. Tiến độ P0 = số chức năng P0 đạt /14; tổng = số chức năng thật đạt /21. Đừng suy từ số ảnh UI. Chỉ báo sẵn sàng PR/demo nếu gate đạt.
