# API Contract v0.1 – baseline để Phát và Thành review
Base: /api/v1. Header Authorization: Bearer <Firebase ID token> cho route bảo vệ. Content-Type application/json. GET /health public. Server derive UID từ token, không chấp nhận userId từ body. JSON camelCase; ids kiểu int (MySQL bigint nếu cần), enum chữ hoa, ngày giờ UTC ISO-8601. Payload thành công dùng JSON object trực tiếp (list dùng items), không trộn nhiều kiểu envelope. Không trả password, token hay đáp án đúng trước khi nộp. Error chuẩn: {"code":"VALIDATION_ERROR","message":"Dữ liệu không hợp lệ","fieldErrors":{"displayName":"Bắt buộc"}}. 400 validation, 401 auth, 403 forbidden/locked, 404 missing, 409 conflict, 429 quota, 502/503 upstream; 204 nếu DELETE thành công. Không log token hoặc raw body riêng tư.

## P0 endpoints
| Method | Path | Request | Response thành công |
|---|---|---|---|
| GET | /health | - | 200 {"status":"ok"} |
| POST | /me/sync | {} | 200 UserProfile (idempotent upsert bằng Firebase UID) |
| GET | /me | - | 200 UserProfile |
| PATCH | /me | {displayName,dailyGoalMinutes} (field tùy chọn) | 200 UserProfile |
| GET | /placement/questions | - | 200 {"items":[Question]} |
| POST | /placement/attempts | {answers:[Answer]} | 201 PlacementResult |
| PUT | /me/learning-profile | {level,source,dailyGoalMinutes} | 200 UserProfile |
| GET | /roadmap | - | 200 Roadmap, theo level hiện tại của user |
| GET | /lessons/{lessonId} | - | 200 LessonDetail; server kiểm tra unlock |
| GET | /lessons/{lessonId}/quiz | - | 200 {"items":[Question]} |
| POST | /lessons/{lessonId}/attempts | {answers:[Answer]} | 201 QuizResult |
| GET | /lessons/{lessonId}/listening | - | 200 {"items":[ListeningQuestion]} |
| POST | /lessons/{lessonId}/listening-attempts | {answers:[Answer]} | 201 ListeningResult |
| GET | /me/progress | - | 200 Progress |
| GET | /scenarios | - | 200 {"items":[ScenarioSummary]} |
| GET | /scenarios/{scenarioId} | - | 200 ScenarioDetail |
| POST | /scenarios/{scenarioId}/complete | {} | 200 {"completed":true} idempotent |
| POST | /conversations | {scenarioId?} | 201 ConversationSession; level từ profile |
| GET | /conversations/{sessionId}/messages | - | 200 {"items":[Message]} (own session) |
| POST | /conversations/{sessionId}/messages | {clientMessageId,text} | 201 {"userMessage":Message,"assistantMessage":Message} |

## P1 endpoints
| Method | Path | Request/response |
|---|---|---|
| GET | /me/saved-vocabularies | vocabulary items |
| PUT | /me/saved-vocabularies/{vocabularyId} | idempotent save |
| DELETE | /me/saved-vocabularies/{vocabularyId} | 204 |
| GET | /me/streak | {currentDays,longestDays,lastStudyDate} |
| GET | /leaderboard | {items:[{rank,displayName,points}]} |
| PUT | /me/device-tokens | {token,platform:"ANDROID"} |
| DELETE | /me/device-tokens | {token} (remove on logout where feasible) |
| POST | /conversations/{sessionId}/feedback | {messageId} -> {original,corrected,explanation} |
Google sign-in, password reset: Firebase SDK (không build password endpoint riêng). Fill/reorder mở rộng Question.type và Answer với schema được duyệt; không thay P0 ngầm.

## Payload mẫu khớp mô hình (dữ liệu giả để frontend mock)
UserProfile:
```json
{"id":1,"displayName":"Learner","email":"learner@example.test","level":null,"dailyGoalMinutes":15}
```
Placement/quiz question:
```json
{"id":101,"type":"SINGLE_CHOICE","prompt":"I ___ a student.","options":[{"id":1001,"text":"am"},{"id":1002,"text":"is"}]}
```
Answer:
```json
{"questionId":101,"optionId":1001}
```
PlacementResult:
```json
{"attemptId":1,"correctCount":15,"totalQuestions":20,"recommendedLevel":"B1"}
```
PUT learning-profile:
```json
{"level":"A1","source":"SELF_SELECTED","dailyGoalMinutes":15}
```
source SELF_SELECTED hoặc PLACEMENT; nếu source=PLACEMENT, server kiểm tra có attempt của user; người dùng vẫn có thể tự chọn level. Không nhận điểm client.

Roadmap:
```json
{"level":"A1","units":[{"id":1,"title":"Introductions","orderIndex":1,"lessons":[{"id":1,"title":"Hello","orderIndex":1,"status":"AVAILABLE"},{"id":2,"title":"About me","orderIndex":2,"status":"LOCKED"}]}]}
```
LessonDetail:
```json
{"id":1,"title":"Hello","level":"A1","unitId":1,"vocabularies":[{"id":1,"word":"hello","meaningVi":"xin chào","example":"Hello, I'm Mai."}],"grammarPoints":[{"id":1,"title":"Verb to be","explanationVi":"Dùng am/is/are.","example":"I am a student."}],"hasListening":true,"hasQuiz":true}
```
QuizResult:
```json
{"attemptId":11,"correctCount":3,"totalQuestions":4,"scorePercent":75,"passed":true,"lessonCompleted":true,"unlockedLessonId":2}
```
Luôn tính score server. Điểm >=70% là đề xuất MVP. Chỉ mở bài sau theo order, hoàn thành và mở khóa trong cùng transaction; retake không giảm tiến độ. Nếu không có bài kế tiếp thì unlockedLessonId=null.
ListeningQuestion: Question bổ sung spokenText (TTS English; UI không cần hiển thị trước khi trả lời); không có đáp án trước submit. ListeningResult: {attemptId,correctCount,totalQuestions,scorePercent}. Không gọi AI/TTS server nếu dùng speech engine Android.
Progress:
```json
{"level":"A1","completedLessons":1,"totalLessons":2,"completionPercent":50}
```
ScenarioSummary = {id,title,level,description}. ScenarioDetail = {id,title,level,description,steps:[{id,orderIndex,partnerText,hints:[string],expectedResponses:[string]}]}; script tự luyện, expectedResponses được phép hiển thị sau thao tác gợi ý; không coi đối sánh ký tự là chấm phát âm.
ConversationSession={id,level,scenarioId:null,createdAt}; Message={id,role:"USER" hoặc "ASSISTANT",text,createdAt}. clientMessageId UUID do client tạo để chống gửi trùng; server unique theo session/clientMessageId, xử lý retry an toàn hoặc trả 409 nếu đang xử lý. Kiểm tra length hợp lý; không gửi raw audio, email hoặc token sang AI. Lỗi upstream trả 429/502/503 thay vì dựng phản hồi.

## Cổng freeze
Phát + Thành duyệt tất cả endpoint P0, fixture, status, kiểu dữ liệu trên; Trí/Đức đọc và phản hồi. Đưa vào Swagger đồng nhất. Nếu đổi đường dẫn/field, PR đồng bộ tài liệu và code consumer; không âm thầm đổi. Đây là contract đề xuất, cần confirm và test thật.
