# Từ vựng cho nhóm Learning

Thư mục Drive mới trả về 0 tệp nhìn thấy. Chưa xác minh được dữ liệu, phiên bản, giấy phép hay số dòng (UNKNOWN). Không dùng nguồn cũ. Khi có bản tải hợp lệ hãy giữ ngoài Git và kiểm tra quyền phân phối trước khi xử lý.

Phương án B dùng nội dung sẵn có trong backend/src/main/resources/db/migration/V2__seed_learning_content.sql ở b2947d8. CSV chỉ để nhóm đối chiếu nội bộ. Không nhập lại vì V2 đã có các dòng này. Không có dữ liệu lấy từ Drive hoặc tự biên soạn thêm.

Từ gốc repo chạy `python docs/handoff/cao_tri_vocabulary/check_seed.py`. Script chỉ đọc format cố định của V2 và tạo lại ba CSV UTF-8. sourceId trỏ tới dòng nguồn, lessonKey là ID bài trong V2, không phải ID từ. Không dùng script với SQL bất kỳ. Xem DATA_QA.md trước khi demo.
