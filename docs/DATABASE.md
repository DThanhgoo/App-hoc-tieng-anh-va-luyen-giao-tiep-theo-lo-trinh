# Database model v0.1 – thiết kế đề xuất
MySQL quan hệ, InnoDB, utf8mb4, FK + index theo quan hệ. DB là nguồn sự thật; Firebase Auth chỉ định danh bằng firebase_uid unique. Không lưu password Firebase, ID token, AI key trong DB. Bảng/field snake_case; id BIGINT auto increment; timestamp UTC. Schema SQL và seed sẽ do Phát viết sau khi team duyệt contract.

## P0 tables
| Table | Field chính (ngoài id/created_at khi cần) | Constraints |
|---|---|---|
| users | firebase_uid, display_name, email, current_level_id nullable, daily_goal_minutes | UNIQUE firebase_uid; email chỉ profile |
| levels | code, title, order_index | UNIQUE code A1/A2/B1 |
| units | level_id, title, order_index | FK levels, UNIQUE(level_id,order_index) |
| lessons | unit_id,title,order_index | FK units, UNIQUE(unit_id,order_index) |
| vocabularies | lesson_id,word,meaning_vi,example | FK lessons |
| grammar_points | lesson_id,title,explanation_vi,example | FK lessons |
| questions | lesson_id nullable, scope PLACEMENT/QUIZ/LISTENING, type, prompt, spoken_text nullable, order_index | placement no lesson; quiz/listening belong lesson |
| question_options | question_id,text,is_correct,order_index | 1 correct for SINGLE_CHOICE |
| quiz_attempts | user_id,lesson_id nullable,scope,correct_count,total_questions,score_percent,recommended_level nullable | FK user, lesson, level when applicable; placement separate by scope |
| user_progress | user_id,lesson_id,completed_at,best_score | UNIQUE(user_id,lesson_id); derive unlock from ordered prerequisites |
| conversation_scenarios | level_id,title,description | FK levels |
| scenario_steps | scenario_id,order_index,partner_text,hints_json,expected_responses_json | UNIQUE(scenario_id,order_index) |
| scenario_completions | user_id,scenario_id,completed_at | UNIQUE(user_id,scenario_id) |
| conversation_sessions | user_id,level_id,scenario_id nullable | FK owner |
| conversation_messages | session_id,role,text,client_message_id nullable,created_at | FK session; unique(session_id,client_message_id) for user messages; idempotency plan |

## P1 tables/extensions
| Table | Field chính | Note |
|---|---|---|
| saved_vocabularies | user_id,vocabulary_id | unique pair |
| user_streaks | user_id,current_days,longest_days,last_study_date | tính ngày theo timezone đã thống nhất |
| device_tokens | user_id,token,platform,updated_at | token unique, quản lý lifecycle |
| question type mở rộng | FILL_BLANK/REORDER | cấu trúc đáp án server-only, duyệt trước |
Bảng xếp hạng lấy điểm từ tiến độ/attempt hợp lệ; quy tắc tránh farm điểm cần duyệt P1.

## Integrity và seed
- Flyway V3 bổ sung khóa gửi lại và bộ đáp án chuẩn hóa cho placement theo người dùng. Flyway V4 liên kết mỗi phản hồi AI với tin nhắn người dùng tương ứng.
- Level A1/A2/B1; mỗi level tối thiểu 1 unit và 2 lessons có vocab/grammar/quiz/listening thực tế. Placement đủ 20 SINGLE_CHOICE; 3 kịch bản có >=3 bước; tất cả seed nội dung tự soạn, không dùng tài liệu bảo hộ không có phép.
- Mở bài đầu nếu đã chọn level; bài sau khi các bài trước đạt ít nhất 70% (đề xuất). Một transaction lưu quiz và upsert completion. Retake giữ best score và completed_at. Không cho user truy cập lesson bị khóa hoặc dữ liệu user khác.
- Không cho client ghi điểm hoặc tự mở khóa. UID do token xác thực. Server chỉ trả DTO, không serialize entity có đáp án hoặc thông tin riêng tư.
- Tránh xóa cascade lịch sử học vô ý. Delete/retention conversation chỉ khi nhóm thống nhất.
- SQL dev có thể chạy bằng MySQL client với DB riêng; không reset DB có dữ liệu. Schema/seed idempotent hoặc hướng dẫn run đúng một lần, versioned. Validate hibernate mapping.
