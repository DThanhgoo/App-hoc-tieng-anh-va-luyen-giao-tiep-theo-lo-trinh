# Phân công – Nguyễn Cao Trí

Branch: `feature/cao-tri-learning`.

Phạm vi: features/onboarding/, roadmap/, lesson/, vocabulary/, quiz/, progress/; feature-specific test/assets.

Không tạo Flutter project mới. Chờ develop có skeleton để tạo branch; chuẩn bị nội dung A1–B1, fixtures hoặc wireframe theo contract trong lúc chờ. Mock repository riêng dev/test, không dùng fake production.

| ID | Task | Priority | Acceptance | Dependency |
|---|---|---|---|---|
| LR-01 | Kiểm tra đầu vào | P0 | 20 Q, submit answers, recommendation, không tự chấm score thật ở client. | FE-05, BE-05 |
| LR-02 | Tự chọn A1–B1 | P0 | Skip test hoặc chọn level, persist learning-profile. | LR-01, BE-05 |
| LR-03 | Roadmap | P0 | Level/unit/lesson API, trạng thái lock/available/complete, empty/error. | LR-02, BE-06 |
| LR-04 | Mở khóa bài | P0 | UI phản ánh trạng thái server sau quiz, locked không navigate; refresh. | LR-03, LR-07, BE-08 |
| LR-05 | Từ vựng flashcard | P0 | Danh sách và flip card, word/meaning/example từ lesson API. | LR-03, BE-06 |
| LR-06 | Ngữ pháp mẫu câu | P0 | Giải thích + example, link nghe theo route nếu có. | LR-03, BE-06 |
| LR-07 | Trắc nghiệm | P0 | GET quiz, submit answer ids, show result, block repeated submit, refresh progress. | LR-03, BE-07, BE-08 |
| LR-08 | Tiến độ | P0 | GET me/progress, reload sau attempt, % đúng, error/loading. | LR-07, BE-08 |
| LR-09 | Điền từ | P1 | Typed input, chấm theo contract đã duyệt và feedback. | BE-07, schema P1 |
| LR-10 | Sắp xếp câu | P1 | Reorder, submit result theo contract P1. | LR-09 |
| LR-11 | Sổ tay từ vựng | P1 | Save/remove/list thật, persist giữa sessions. | BE-12 |

## Gate
Đọc AGENTS.md và các docs liên quan. Bắt đầu đúng task ID, chạy test/build, báo diff và blocker. Không nhận task của thành viên khác; yêu cầu review khi sửa shared code.
