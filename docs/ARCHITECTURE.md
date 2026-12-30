# Architecture v1.0
Flutter UI -> ViewModel(ChangeNotifier) -> Repository -> ApiClient(Dio)/Firebase SDK. Spring Boot Controller -> Service -> Repository(JPA) -> MySQL. Firebase Auth xác thực client, Firebase Admin verify ID token server. Không cho app kết nối MySQL trực tiếp. AI API chỉ gọi từ Spring Boot. Speech-to-text và TTS chạy qua abstraction Flutter trên Android, không phải chấm phát âm.

## Bố cục repository (tạo khi bootstrap)
```text
EnglishLearningApp/
  AGENTS.md
  README.md
  docs/
  database/
  mobile/
    android/
    assets/
    lib/
      main.dart
      app.dart
      core/{config,network,routes,theme,widgets}/
      features/
        auth/ home/ profile/ streak/ notification/ leaderboard/
        onboarding/ roadmap/ lesson/ vocabulary/ quiz/ progress/
        conversation/ ai_tutor/ listening/ speech/
    test/
    pubspec.yaml
  backend/
    pom.xml
    mvnw
    src/main/java/com/englishlearning/
      config/ controller/ service/ repository/ entity/ dto/ security/ exception/
    src/main/resources/
    src/test/
```
Mỗi module dùng models/, views/, viewmodels/, repositories/, widgets/ khi cần. Không tạo các folder rỗng hàng loạt hay class placeholder vô nghĩa. Shared network xử lý baseUrl, timeout, Firebase ID token và HTTP status. Repository typed, async Future, mapping JSON. ViewModel biểu diễn idle/loading/success/error; UI riêng logic.

## Route contract Flutter (tên baseline, Thành sở hữu đăng ký)
| route | owner | arguments |
|---|---|---|
| /login, /register, /forgot-password | Thành | - |
| /home, /profile | Thành | - |
| /onboarding, /placement, /roadmap | Trí | - |
| /lesson | Trí | lessonId:int |
| /quiz | Trí | lessonId:int |
| /progress | Trí | - |
| /listening | Đức | lessonId:int |
| /conversation | Đức | - |
| /scenario | Đức | scenarioId:int |
| /ai-tutor | Đức | optional scenarioId:int |
| /streak, /notifications, /leaderboard | Thành | - |
Muốn thêm route, đề xuất cho Thành; module chỉ export screen và route arguments. Auth gate: Firebase signed out -> login; signed in -> sync profile; nếu chưa có level -> onboarding; có level -> home. Không yêu cầu module tự dựng MaterialApp.

## Data & integration
- Tấn Phát sở hữu server contract và schema; Thành sở hữu ApiClient và user session. Trí/Đức tạo repository interface + fake/real implementations để test riêng, chọn mock bằng config debug tường minh. Backend lỗi thì hiển thị lỗi; không tự mock im lặng.
- Lesson unlock, placement/quiz grade, progress và ownership tính ở server; UI hiển thị theo response. Không tin userId/điểm từ client.
- SpeechService (Đức): start/stop listening, speak/stop, supported/permission/error; xử lý lifecycle và không nghe khi TTS đang phát. Trí gọi module listening qua route.
- AI model trả hội thoại text; không gọi provider trực tiếp từ app. Nếu AI lỗi, hiển thị lựa chọn kịch bản; không thay thế AI response ngầm. Mỗi request thông báo loading và chặn gửi trùng.
- Firebase Auth SDK quản lý token; Dio lấy token hiện hành, gửi Bearer; khi 401 chỉ thử refresh một lần có kiểm soát, sau đó yêu cầu đăng nhập lại.
