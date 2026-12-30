# Phân công – Tấn Phát

Branch: `feature/tan-phat-backend`.

Phạm vi: backend/, database/; docs/API_CONTRACT.md & DATABASE.md (review cùng Thành).

Tập trung API và schema; không tự viết Flutter UI. Tấn Phát chịu trách nhiệm chọn phiên bản Spring Boot/JDK tương thích, review contract với Thành và unblock nhóm. Chuẩn bị fixture thật sớm, dựng backend slice nhỏ thay vì làm tất cả entity trước.

| ID | Task | Priority | Acceptance | Dependency |
|---|---|---|---|---|
| BE-01 | Khởi tạo Spring Boot/Maven | P0 | Wrapper, Java/Spring version, /api/v1/health 200, env config, build/test chạy. | Docs approved |
| BE-02 | MySQL schema + seed | P0 | Schema/seed theo DATABASE.md, A1–B1 mỗi level 2 bài, 20 placement, 3 scenarios, validate schema. | BE-01 |
| BE-03 | Firebase Admin & security | P0 | Verify ID token, auth 401/403 đúng, profile ownership; không commit service account. | BE-01 |
| BE-04 | API hồ sơ người dùng | P0 | /me/sync upsert, GET/PATCH /me, không nhận UID client, persist. | BE-02, BE-03 |
| BE-05 | Placement và chọn trình độ | P0 | GET questions không lộ đáp án; POST attempts server chấm; PUT learning-profile; validation. | BE-02, BE-04 |
| BE-06 | Roadmap và bài học | P0 | API roadmap/lesson theo level, dữ liệu seed, check locked; quiz/listening question endpoints. | BE-02, BE-05 |
| BE-07 | Quiz và luyện nghe attempts | P0 | Chấm trên server, lưu attempts, DTO khớp contract, không tin điểm client. | BE-06 |
| BE-08 | Progress và unlock | P0 | Transaction pass >=70%, retake không giảm, next lesson mở, /me/progress đúng. | BE-07 |
| BE-09 | Hội thoại kịch bản | P0 | List/detail scenarios, complete idempotent, data đúng level. | BE-02, BE-04 |
| BE-10 | AI hội thoại | P0 | Provider thật qua server, session/message ownership, timeout/error, clientMessageId, không lộ key. | BE-04, AI key |
| BE-11 | Swagger & API tests | P0 | Swagger khớp baseline, smoke/negative tests, Maven test pass; ghi blocker. | BE-01..10 |
| BE-12 | Sổ tay từ vựng | P1 | Save/remove/list theo user, unique, persist. | BE-06 |
| BE-13 | Streak & leaderboard | P1 | Tính điểm/ngày server, quy tắc timezone/rank rõ, không lộ email. | BE-08 |
| BE-14 | FCM | P1 | Device token CRUD auth, test gửi nhắc học opt-in, không commit key. | BE-03 |
| BE-15 | AI sửa ngữ pháp | P1 | Feedback original/corrected/explanation, ownership, upstream errors. | BE-10 |

## Gate
Đọc AGENTS.md và các docs liên quan. Bắt đầu đúng task ID, chạy test/build, báo diff và blocker. Không nhận task của thành viên khác; yêu cầu review khi sửa shared code.
