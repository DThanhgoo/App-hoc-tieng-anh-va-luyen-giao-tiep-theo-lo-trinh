# Product requirements v1.0
Đối tượng: học sinh, sinh viên A1–B1. Android. Có kiểm tra đầu vào hoặc tự chọn trình độ. Học theo thứ tự, giao tiếp theo kịch bản và AI. 21 chức năng đã được người dùng chốt. Trọng số 14/21 chỉ tính số chức năng; không đồng nghĩa 2/3 công sức.

| # | Chức năng | Mức | FE chủ sở hữu | Tiêu chí nghiệm thu tối thiểu |
|---:|---|---|---|---|
| 1 | Đăng ký, đăng nhập, quên mật khẩu | P0 | Thành | Email/password Firebase thật, thông báo lỗi, reset email, logout |
| 2 | Đăng nhập Google | P1 | Thành | Tài khoản Google thật, sync hồ sơ, lỗi/cancel rõ |
| 3 | Hồ sơ cá nhân | P0 | Thành | Xem và sửa tên/mục tiêu lưu server, reload còn dữ liệu |
| 4 | Kiểm tra đầu vào | P0 | Trí | Trả lời bộ câu hỏi, server chấm, đề xuất A1/A2/B1 |
| 5 | Tự chọn trình độ A1–B1 | P0 | Trí | Có thể bỏ qua test, lưu trình độ, tải roadmap tương ứng |
| 6 | Mở khóa bài theo tiến độ | P0 | Trí | Bài đầu mở, bài sau chỉ mở khi đạt tiêu chí; server chặn truy cập bài khóa |
| 7 | Từ vựng & flashcard | P0 | Trí | Xem từ, nghĩa, ví dụ và lật thẻ; dữ liệu từ bài học |
| 8 | Ngữ pháp & mẫu câu | P0 | Trí | Hiển thị giải thích, ví dụ và mẫu câu theo bài |
| 9 | Luyện nghe | P0 | Đức | Nghe câu tiếng Anh, chọn đáp án, nộp và thấy đúng/sai |
| 10 | Trắc nghiệm | P0 | Trí | Nộp câu trả lời, server chấm, lưu kết quả |
| 11 | Điền từ & sắp xếp câu | P1 | Trí | Nhập/sắp xếp, kiểm tra đúng/sai, phản hồi |
| 12 | Sổ tay từ vựng | P1 | Trí | Thêm/bỏ từ; lưu theo người dùng |
| 13 | Hội thoại kịch bản | P0 | Đức | Chọn tình huống, tương tác nhiều lượt, hoàn thành |
| 14 | Hội thoại AI | P0 | Đức | Gửi tin, AI provider thật phản hồi; lỗi rõ, không giả AI |
| 15 | Nhận diện giọng nói | P0 | Đức | Xin quyền mic, chuyển lời nói thành text, có thể sửa trước gửi |
| 16 | Đọc câu trả lời | P0 | Đức | TTS tiếng Anh trên Android, play/stop, fallback nếu thiếu voice |
| 17 | AI sửa lỗi ngữ pháp | P1 | Đức | Trả câu gốc, câu sửa và giải thích; không tự khẳng định chấm phát âm |
| 18 | Thống kê tiến độ học | P0 | Trí | Hiển thị số bài hoàn thành và % từ MySQL; mở lại đúng |
| 19 | Streak | P1 | Thành | Tính theo ngày học server và múi giờ thống nhất |
| 20 | Nhắc nhở học | P1 | Thành | Opt-in thông báo, quyền Android, nhận FCM thử |
| 21 | Bảng xếp hạng | P1 | Thành | Xếp hạng điểm tiến độ server, dùng tên hiển thị, không lộ email |

## Nghiệp vụ MVP (baseline đề xuất cần duyệt)
- Nội dung tối thiểu: mỗi A1/A2/B1 có ít nhất 1 unit, 2 bài có nội dung từ vựng, ngữ pháp, nghe/quiz để demo khóa/mở. Chuẩn bị ít nhất 3 tình huống hội thoại thực tế. Không khẳng định bộ nội dung là khóa học CEFR đầy đủ.
- Placement 20 câu (8 từ vựng, 6 ngữ pháp, 4 đọc hiểu, 2 giao tiếp); 0–8=A1, 9–14=A2, 15–20=B1. Đây là ngưỡng demo, không phải chứng chỉ/đánh giá CEFR chuẩn. Người dùng được chọn trình độ khác.
- Đạt quiz >= 70% (đề xuất): hoàn thành bài và mở bài tiếp theo trong level, điểm do server xác định. Retake không làm giảm tiến độ đã mở khóa. Listening có bài tập riêng trong lesson; không bắt buộc hoàn thành listening để unlock MVP.
- Xác định daily goal/minutes trong onboarding, tự chọn lại level; giữ lịch sử tiến độ của từng level.
- AI hội thoại trả lời phù hợp level; có fallback kịch bản với nhãn rõ, không đếm AI là đã hoàn thành nếu provider không hoạt động.
- Không triển khai gamification phức tạp, chấm phát âm chuyên sâu, Web/iOS, admin CMS trong MVP.

## Cổng nghiệm thu giai đoạn 1
Android APK chạy được; luồng đăng ký/đăng nhập -> test hoặc tự chọn -> roadmap -> lesson -> quiz -> mở bài -> xem progress; thử kịch bản, mic, TTS và hội thoại AI thật. Backend hoạt động và MySQL lưu dữ liệu; bàn giao trạng thái từng chức năng.
