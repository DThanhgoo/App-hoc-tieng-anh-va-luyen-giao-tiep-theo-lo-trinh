# Kiểm tra nội dung V2

SHA-256 `795c81e0aecfb06cc7322eac4a4b7d58990ea2940707aaa5ee55ad20d7c9e2af`

- Script đọc được 30/30 dòng, 0 trường trống, 0 trùng theo từ + nghĩa + bài. Cả 30 ví dụ có từ mục tiêu. Đã đọc lại CSV và so từng trường. Đối chiếu được 30 dòng với 6 bài trong SQL, chưa đối chiếu API.
- Codex rà soát nghĩa và ngữ cảnh 30 dòng. Không dịch mới. REVIEWED là đã rà soát nội dung, còn chờ nhóm duyệt. A1 có 10, A2 có 8, B1 có 10 dòng REVIEWED. Trình độ theo seed, không xác nhận CEFR độc lập.
- Hai mục NEEDS_REVIEW ở bài 4. Đề xuất dịch nearby là “ở gần đây” trong câu hỏi về hiệu thuốc. Intersection là “giao lộ”, có thể là ngã ba, không nhất thiết là ngã tư. Phát quyết định có cập nhật bằng migration mới hay không.
- Chọn bài 1 Hello and Greetings để thử 5 thẻ. Phát kiểm tra DB thật, gọi GET /lessons/1 với tài khoản A1 có quyền, so word, meaningVi, example và ID từ do DB cấp. Kiểm tra dấu trên Android, đổi thẻ, phát âm và quiz. Số dòng thực đã nhập DB, được nhóm phê duyệt và chạy trên Android đều chưa xác minh.
