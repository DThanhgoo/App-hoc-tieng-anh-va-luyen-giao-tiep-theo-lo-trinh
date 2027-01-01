# Kiểm tra dữ liệu ngày 02/01/2027

SHA-256 bản CSV final UTF-8 BOM
`bc54732d660246184dd159d15de71f43dee1288001af2c943bb749a87de896e0`

| Kiểm tra | Kết quả |
|---|---|
| Tổng và hợp lệ về cấu trúc | 4.978 / 4.978. Không suy ra đủ 5.000 từ. |
| ID sai, ID trùng, nhóm trùng từ + POS + ví dụ | 0, 0, 0 |
| A1 / A2 / B1 / B2 | 400 / 797 / 1.394 / 2.387. B2 gắn OUT_OF_SCOPE. |
| Thiếu meaning_vi / example_vi / IPA gốc | 4.978 / 4.978 / 8 |
| Mẫu “They used the word … in context.” | 1.601 trên toàn nguồn, đã thay 4 trong phần rà soát. Các dòng khác vẫn gắn cờ, không dùng demo. |
| Ví dụ thiếu từ nguyên dạng | 954 cần đối chiếu, có thể là biến thể chia động từ. Các cờ có thể giao nhau. |
| Rà soát nội dung bởi Codex | 63 từ. Bổ sung 63 nghĩa và 63 bản dịch cho 63 câu tiếng Anh mới, sửa 9 nhãn POS theo ngữ cảnh. |
| Demo | 60 từ, A1/A2/B1 mỗi cấp 20, 6 bài mỗi bài 10. Đã kiểm tra từng câu và nghĩa, chờ Phát duyệt. |
| Ngoài demo đã sửa | the và an là mạo từ xác định và không xác định, are là động từ. Chưa gán bài, chỉ có trong bản chuẩn hóa riêng. |
| Chưa rà soát nội dung | 2.528 NEEDS_REVIEW trong phạm vi, 2.387 ngoài phạm vi. Còn 4.915 dòng chưa dịch tính cả B2. |
| MySQL | Không nhập. Số dòng thực có trong DB chưa xác minh. |

Script kiểm tra cấu trúc, cột, trùng, POS song ngữ và mẫu câu trên toàn bộ nguồn. REVIEWED chỉ áp dụng cho nghĩa được chọn trong câu đã biên soạn. Chưa thẩm định toàn bộ bản nguồn hoặc chuẩn CEFR. Bốn test Python bao gồm dấu tiếng Việt, ngoặc kép, xuống dòng trong CSV, sai số cột, thiếu dữ liệu, trùng và đối chiếu JSON.

## Dự phòng V2

SHA-256 V2 `795c81e0aecfb06cc7322eac4a4b7d58990ea2940707aaa5ee55ad20d7c9e2af`. Đọc 30/30 dòng, 0 thiếu, 0 trùng, rà soát 28 đạt và 2 cần sửa ở bài 4. Đề nghị Phát dùng “giao lộ” cho intersection vì giao lộ có thể là ngã ba và “ở gần đây” cho nearby trong câu hỏi vị trí hiệu thuốc. Không ghi đè lịch sử migration. Không cộng 30 dòng này vào số 60 từ demo mới.
