# Review Stitch → Flutter – những điểm phải chỉnh khi triển khai

Hai ZIP gốc có tổng 18 ảnh, gồm 16 ảnh Part1 và 2 ảnh Part2. Ảnh không chỉnh sửa. Toàn bộ screen đã được xem ở kích thước gốc; HTML mẫu chỉ được đọc như tham chiếu nội dung, không tái sử dụng web code. Đây là review thiết kế và đối chiếu baseline contract, chưa phải kết quả test Flutter.

## P0: sửa behavior trước khi merge
| Màn hình | Chi tiết ảnh / rủi ro | Quy tắc code |
|---|---|---|
| Home | Minh Anh, 14/20, lesson 15, A1 hoàn thành, B1 chưa bắt đầu, 10 phút là mẫu | hiển thị GET /me, /me/progress, /roadmap; chỉ có dữ liệu level hiện tại. Bỏ trạng thái tổng hợp level khác, thời lượng/hình thức không có trong API. Nút tiếp tục chỉ khi có bài hợp lệ. |
| Roadmap | thẻ chọn A1–B1 và trạng thái mẫu | đổi level cần xác nhận, persist bằng PUT learning-profile source SELF_SELECTED, reload server. GET roadmap chỉ level hiện tại. Không đánh dấu level khác đã hoàn thành hoặc tự mở bài. Bài LOCKED không điều hướng; xử lý 403. |
| Profile | avatar, goal B1, 420 từ, streak, nhắc học, hint/autoplay; ảnh thiếu chỉnh hồ sơ và logout | cần nút chỉnh tên/dailyGoalMinutes và đăng xuất. Không giả số từ/mục tiêu level khác; hành vi hint/autoplay chỉ khi có thiết kế lưu local được nhóm duyệt; reminder/streak P1 không bấm giả. |
| Login/register/reset | email/tên hiển thị mẫu, đăng ký ghi 8 ký tự | input trống với hint, không prefill dữ liệu mẫu. Validation phù hợp Firebase policy đã duyệt (chốt UI 8 ký tự nếu policy hỗ trợ); xác nhận mật khẩu, trạng thái chờ, ẩn/hiện password; không tự làm password endpoint. Reset success chỉ khi SDK báo thành công, thông báo chung không suy đoán tài khoản tồn tại. |
| Onboarding | mục tiêu và thời gian 5 phút | dùng lựa chọn mục tiêu đề xuất và validate backend, không hardcode thời gian nếu không có cơ sở; lưu khi xác nhận level. Nếu kiểm tra, giữ goal tới kết quả. |
| Placement test/result | 20 câu, 14/20 = 70%, A2 mẫu | lấy câu hỏi từ server và ID lựa chọn; không có đáp án trước nộp, chọn chưa đồng nghĩa đúng. Kết quả thật correctCount/totalQuestions/recommendedLevel. Client gửi source PLACEMENT khi chấp nhận đề xuất sau attempt, SELF_SELECTED nếu tự chọn/đổi. Baseline seed/threshold đề xuất 0–8 A1, 9–14 A2, 15–20 B1: do server quyết định. Không coi bài test demo là chứng chỉ CEFR. |
| Lesson | IPA, loại từ, mô tả/thời lượng, dịch ví dụ, số câu nghe/quiz không có trong DTO mẫu | lấy title/level/unitId/vocabularies(word,meaningVi,example)/grammarPoints(title,explanationVi,example)/hasListening/hasQuiz. Chỉ hiện trường có dữ liệu; không suy ra IPA hoặc gán câu ví dụ mẫu. CTA mở đúng lessonId và chỉ có nếu hasListening/hasQuiz. |
| Flashcard | mặt trước, IPA, 1/8 và nút nghe mẫu | hỗ trợ 2 mặt, nghĩa và ví dụ thật, tổng card từ API. TTS qua SpeechService do Đức quản lý; lỗi TTS vẫn học được. Không chấm phát âm bằng chữ khớp. |
| Listening | 0:08 giả định, nút phát và nghe lại | phát spokenText bằng TTS, không lộ transcript/đáp án khi kiểm tra; chỉ hiện duration nếu engine cung cấp đáng tin. Lưu lựa chọn theo questionId/optionId, nộp attempt đúng contract và hiện kết quả aggregate. Không chấm đoán tại client. |
| Quiz | 10 câu mẫu, option xanh | hiển thị đúng số câu nhận từ API, disable khi chưa chọn/submitting, không đánh dấu đúng nếu chưa có kết quả. Server chấm và quyết định unlock. |
| Quiz result | hai nút demo "Đạt (80%) / Chưa đạt (60%)", bài tiếp theo mẫu | bỏ hẳn bộ chọn trạng thái demo. Render nội dung theo passed/scorePercent/lessonCompleted/unlockedLessonId, số câu sai = total - correct. Khi fail chỉ báo kết quả, làm lại/xem roadmap; khi pass và có ID kế tiếp mới có CTA; refresh roadmap/progress. Retake không khóa lại bài đã hoàn thành. |
| Conversation hub | gợi ý B1 khi user A2; AI grammar "sắp ra mắt" | lọc scenario đúng level bằng dữ liệu server (Phát kiểm tra filter). Chọn kịch bản có thể là list/modal trong feature; nếu không có tình huống thì empty. Không quảng cáo sửa ngữ pháp như đã hoạt động. |
| Scripted | gợi ý cụ thể và nút hoàn thành ở lượt 2/4 | show hints và expectedResponses khi người học yêu cầu; nút hoàn thành chỉ enabled sau bước cuối, POST complete idempotent. Khi lỗi vẫn hiển thị retry, không đánh dấu complete giả. |
| AI chat | chip demo "Mặc định/Đang nghe/Đang nghĩ/Lỗi mạng", badge "Trực tuyến", tin nhắn có sẵn | bỏ thanh đổi state demo. Trạng thái theo thao tác/response thật, không gắn nhãn online giả. Tạo session, tải lịch sử theo contract; POST duy nhất clientMessageId UUID (reuse khi retry cùng message), không gửi trùng. STT nhập text có thể chỉnh; TTS speak/stop. Timeout/quota lỗi hiển thị retry hoặc gợi ý script, không fake response. API key ở Spring Boot. |
| Progress | tổng 26/52 xuyên 3 trình độ, per unit mẫu | /me/progress chỉ current level. Số còn lại từ total-completed, per-unit từ roadmap hiện tại nếu đủ data. Bỏ tổng đa cấp chưa có nguồn; nút tiếp tục theo bài AVAILABLE hợp lệ. |

## Review contract trước khi code (Thành + Phát)
Những field trong ảnh như durationMinutes, IPA, partOfSpeech, bản dịch example, tổng số từ, tiến độ mọi level, số bài mọi level, bài hiện tại dạng metadata, goal target level, tình trạng online không thuộc baseline mẫu. **Không tự thêm** vào DTO/API/DB. Bỏ hoặc chỉ render khi dữ liệu đã được duyệt. Nếu thực sự cần, lập đề xuất field, nullable, endpoint, response example, ảnh hưởng schema/consumer; chỉ sửa sau review. Không chặn vertical slice vì các chi tiết trang trí.

## Gate nghiệm thu giao diện
- [ ] Theme 1 bản, 4 tab đúng, route/auth gate dùng chung, chuyển màn hình đúng đối tượng, không overflow.
- [ ] Loading/error/empty, validation, back, keyboard, không giả fixture production.
- [ ] Auth thật + profile reload, chọn level thật → roadmap → lesson → quiz pass/fail → unlock → progress.
- [ ] Script hoàn thành, listening submit, speech permission denied/unavailable vẫn không crash; AI thật có session/retry hoặc ghi rõ blocker.
- [ ] Không tự thêm framework, package, route, contract, chỉnh shared file trái owner; git diff --check.
- [ ] flutter analyze, flutter test, Android smoke test; backend test/Swagger kiểm chứng endpoint. Không báo pass khi chưa chạy.
- [ ] Thành ghép branch bằng PR, ghi chính xác số chức năng Done/Mock-only/Blocked/P1. Deadline sprint trước 03/01/2027.

Lưu ý: yêu cầu luyện nghe mô tả “thấy đúng/sai”, trong khi ListeningResult baseline chỉ có điểm tổng hợp. P0 có thể hiện tổng đúng/sai; nếu giảng viên yêu cầu feedback từng câu thì Phát/Thành duyệt thêm dữ liệu sau submit, không để đáp án lộ trong GET. Cần xác nhận acceptance trước khi đánh dấu Done.
