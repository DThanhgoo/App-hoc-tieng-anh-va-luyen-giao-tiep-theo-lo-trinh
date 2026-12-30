# UI Guidelines – baseline đề xuất
Material Design 3, Android portrait là chính, responsive với màn hình nhỏ. Một theme/MaterialApp trong app.dart, không tạo app riêng trong mỗi feature.
- Màu đề xuất: primary #2563EB, secondary #14B8A6, background #F8FAFC; text #0F172A, success #15803D, error #B91C1C. Thành có quyền chốt palette với nhóm trước code.
- Font hệ thống Roboto, tập trung readability; dùng textTheme thay vì hard-code nhiều bộ font. UI tiếng Việt, bài học/câu hội thoại tiếng Anh có nghĩa/chú thích tiếng Việt khi phù hợp.
- Padding 16dp, gap 8/12/16/24dp, vùng chạm >=48dp, nút CTA chính rõ ràng. Màu không phải dấu hiệu duy nhất của đúng/sai/khóa: icon + label.
- Shared widgets: AppScaffold, PrimaryButton, LoadingView, ErrorView(retry), EmptyView. Thành tạo khi cần; các feature tái sử dụng.
- Bottom nav đề xuất: Trang chủ, Lộ trình, Giao tiếp, Cá nhân; Progress xem từ Home/roadmap, không tạo nav riêng.
- Form validation, obscure password, disable submit khi request pending; lỗi có tiếng Việt, không hiện raw exception hoặc secrets. Loading, error, empty, offline, back behavior.
- Onboarding/test: bước chọn mục tiêu, test hoặc skip, đề xuất level, xác nhận.
- Roadmap: level, unit, lesson trạng thái LOCKED/AVAILABLE/COMPLETED; thẻ học, flashcard, ngữ pháp, quiz, kết quả.
- Conversation: kịch bản, AI chat bubbles, text input, mic xin quyền đúng lúc, playback, retry. Không dùng icon mic đơn độc khi đang thu; có indicator và nút dừng. Không hiển thị chấm phát âm giả.
- Flutter test ở kích thước mobile nhỏ; kiểm tra keyboard tránh overflow, contrast, scaling.
