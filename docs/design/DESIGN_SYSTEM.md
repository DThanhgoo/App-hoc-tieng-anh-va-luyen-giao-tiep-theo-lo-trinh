# Design system – English Roadmap
## Phạm vi
Tham chiếu UX/UI từ Stitch cho Android portrait, A1–B1, học sinh/sinh viên. Phong cách sáng, thẻ nội dung bo góc, màu xanh dương chủ đạo và xanh ngọc cho tiến độ. English Roadmap là tên giao diện tạm. UI tiếng Việt; nội dung học tiếng Anh và chú giải tiếng Việt khi có trong dữ liệu.

## Theme tập trung (Thành – FE-03)
Dùng Material 3, một MaterialApp, ThemeData/ColorScheme/textTheme trong core/theme. Tái sử dụng file đã tồn tại, tên class không bắt buộc nếu baseline tương đương. Không tạo MaterialApp riêng ở module, không copy CSS/HTML, không WebView ảnh thiết kế.

| Token đề xuất | Hex | Vai trò |
|---|---|---|
| primary | #2563EB | CTA, lựa chọn, tab active, bubble học viên |
| secondary | #14B8A6 | thanh tiến độ, nhấn nhẹ |
| background | #F8FAFC | nền page |
| surface | #FFFFFF | card, form, bubble trợ lý |
| text | #0F172A | chữ chính |
| text secondary | #3F465C | mô tả |
| border | #E2E8F0 | viền, divider |
| primary container | #DBE1FF | nút phụ, active chip |
| muted surface | #F1F5F9 | disabled/neutral |
| mint container | #B4FFF1 | hoàn thành, badge tích cực |
| mint text | #006B5F | chữ/icon trên nền mint hoặc sáng |
| success | #15803D | thông báo đúng/đạt |
| error | #B91C1C | lỗi/thất bại |
| error container | #FFDAD6 | nền thông báo lỗi |

Palette giữ các màu baseline UI_GUIDELINES và bổ sung từ bản Stitch; theme có thể lệch nhẹ so với PNG do Material 3 và độ tương phản. Chữ trên CTA xanh dương là trắng, chữ thường trên nền mint dùng màu tối (không dùng teal nhạt cho chữ nhỏ). Luôn có chữ/icon ngoài màu để biểu thị trạng thái.

## Kích thước & typography
- Ảnh 390 px chiều rộng, chiều cao thay đổi 884–1079 px; chỉ là ảnh tham chiếu, KHÔNG dùng pixel ảnh làm kích thước cứng. Dùng dp, Constraints, LayoutBuilder khi cần, SafeArea.
- Padding màn hình 16dp, nhịp khoảng cách 8/12/16/24dp; card radius 12–16dp, input/button radius 12dp; CTA cao tối thiểu 48dp, touch target >=48dp. Card viền mảnh, shadow nhẹ; không thêm hiệu ứng phức tạp.
- Roboto hệ thống: headline 24sp semibold/bold; section title 16–18sp semibold; body 14–16sp; label 12–14sp. Ưu tiên textTheme, hỗ trợ Android font scale và xuống dòng, không cố thu font để ép chữ.
- Scroll nội dung dài (lesson, roadmap, onboarding, conversation hub), CTA cuối có thể cố định trong SafeArea; bàn phím không che input/nút; test màn hình hẹp 320–360dp và emulator Pixel 4.
- Dùng Material Icons phù hợp, không nhúng ảnh PNG làm cả screen. Badge mang thông tin, bỏ label trùng hoặc dữ liệu không có.

## Components dùng chung
Thành sở hữu và duyệt thay đổi. Tên chỉ tham chiếu, ưu tiên component đã có.
| Thành phần | Dùng ở đâu, quy tắc |
|---|---|
| AppScaffold / AppShell | nền, SafeArea, app bar; shell 4 tab chính |
| PrimaryButton / secondary button | CTA, disabled/loading chặn double submit |
| Form field | label, icon nếu hữu ích, validation, obscure mật khẩu |
| AppCard | card với padding/viền/radius theme |
| Level badge | A1 Cơ bản / A2 Sơ trung cấp / B1 Trung cấp; lấy level thật |
| Status badge | COMPLETED = Hoàn thành, AVAILABLE = Đang mở, LOCKED = Đã khóa; kèm icon |
| Progress indicator | phần trăm hoặc số câu/số bài thật; tránh chia 0 |
| LoadingView / ErrorView / EmptyView | loading rõ, lỗi tiếng Việt + retry khi phù hợp, dữ liệu trống có hướng dẫn |
| Choice option | chưa chọn/đã chọn/disabled; đúng/sai chỉ khi có kết quả thật |
| Chat bubble (Đức sở hữu feature) | trợ lý/đối tác bên trái sáng; người học bên phải xanh, ngắt dòng dài; speak/stop |

## Navigation
4 tab chính: Trang chủ, Lộ trình, Giao tiếp, Cá nhân. Header rõ màn hình hiện tại, tab active cả hình và chữ. Không thêm tab tiến độ; truy cập qua Home/roadmap. Màn auth, onboarding, bài học, quiz, flashcard, nghe, hội thoại chi tiết, tiến độ dùng màn hình tập trung có back/close đúng ngữ cảnh. Giữ route map trong ARCHITECTURE.md (Thành đăng ký); flashcard và kết quả là subview/subscreen của route owner hoặc route mới khi được Thành duyệt. Không hardcode chuyển tới screen không thuộc stack.

## States, accessibility & privacy
- Mỗi screen có loading, content, empty/error tùy trường hợp; retry chỉ gọi lại request an toàn. Không ngầm chuyển mock khi API lỗi. Mock dev/test phải rõ config; báo demo mock.
- Disable CTA khi submit, validate input, không render status demo switch. Quay lại khỏi quiz/câu hỏi chưa nộp có xác nhận khi phù hợp. Không hiển thị số điểm/tiến độ tự suy từ sample.
- Dùng semantics cho icon microphone/play/back, trạng thái selected/disabled, thông báo đang nghe/đang nghĩ; cho phép nhập text khi mic bị từ chối. TTS không chạy đồng thời STT.
- Không hiện raw exception, token, email mẫu như tài khoản thật. Không log transcript riêng tư hoặc secrets.
- Checklist: portrait, màn hẹp, text scale, keyboard, scroll, 48dp, contrast, loading,error, empty, navigation, real API. Không coi ảnh đẹp là chức năng Done.
