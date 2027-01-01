# Học liệu bàn giao Phát

Dùng [exports của nhóm](https://drive.google.com/drive/folders/1cKmucutsXZYmo3NeX6kx3kmU6fDl1cfb), bản vocab_5000_final.csv cập nhật 01/01/2027 10:11:26 UTC, 790.308 byte. Chỉ đọc CSV final. Không nối thêm JSON, XLSX, file bị loại hoặc các batch. Không tải gói audio vào APK.

Từ thư mục này, dùng Python 3.10+ và thư viện chuẩn. Thay đường dẫn mẫu bằng nơi lưu file gốc và thư mục đầu ra riêng ngoài repo.

```powershell
python -B check_seed.py
python -B prepare.py E:/nguon/vocab_5000_final.csv E:/nguon/tri_vocab
python -B test_prepare.py
```

- check_seed.py chỉ đọc SQL V2, xuất seed_reviewed.csv, seed_mapping.csv và needs_review.csv (2 dòng V2 cần sửa). Script chỉ phù hợp cú pháp V2 hiện tại.
- demo.psv là bảng biên soạn nghĩa, từ loại và ví dụ mới theo bài. prepare.py đối chiếu theo trình độ và từ của bản final, lấy ID nguồn để truy vết, không dùng ID này để ghi DB. Bản nguồn hiện tại không trùng từ. Khi nguồn thay đổi cần kiểm tra lại từng nghĩa trước khi chạy.
- vocabulary_demo_reviewed.csv và .json chứa cùng 60 dòng. Chọn một bản. lesson_mapping.csv đề xuất 10 từ cho mỗi bài V2. Không coi là xác nhận đã nhập.
- Đầu ra riêng ngoài Git gồm vocabulary_full_normalized.csv (có cờ chất lượng từng dòng), demo_metadata.csv (60 từ kèm IPA và audio_url), needs_review.csv (2.528 dòng A1–B1 còn lại). Chỉ chia sẻ nội bộ theo quyền nguồn. Không dùng cả tập làm dữ liệu demo.
- Không phân phối lại bản xuất Drive, IPA, ví dụ gốc hoặc audio. Bản trong repo dùng từ đơn, mã tham chiếu, nội dung song ngữ tự biên soạn và phân loại theo nghĩa dùng trong câu. Chưa xác minh giấy phép công khai nguồn gốc.

## Tích hợp

Phát đối chiếu theo bài, từ, từ loại và nghĩa trước khi seed bằng migration mới, tránh nhập lại V2. Với GET /api/v1/lessons/{lessonId}, ánh xạ word → word, meaning_vi → meaningVi, example_en → example và cấp ID số qua DB. POS, IPA, example_vi và audio_url không thuộc DTO. Thử bài 1 trước, kiểm tra 5 từ cũ và 10 đề xuất mới, sau đó kiểm tra dấu, lật thẻ, nghe, grammar và quiz. Không chỉnh V1/V2.
