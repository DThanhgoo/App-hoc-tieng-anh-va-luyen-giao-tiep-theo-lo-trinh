# Technology stack
## Đã thống nhất
Android, Flutter + Dart, Material 3, MVVM + feature-first, Provider/ChangeNotifier, Dio, Navigator, SharedPreferences, Firebase Auth/FCM, speech_to_text, flutter_tts, Flutter Test. Java, Spring Boot, MySQL, Spring Data JPA/Hibernate, REST JSON, Spring Security, Firebase Admin SDK, Jakarta Validation, Maven, Swagger/OpenAPI, JUnit 5, Postman. GitHub, Jira, Confluence (quản lý), Figma (thiết kế), VS Code/Android Studio/IntelliJ.

## Cấu hình đề xuất khi bootstrap
- Flutter stable: Thành chạy flutter --version và flutter doctor -v; chốt chính xác bản Flutter/Dart trên cùng commit; theo Flutter toolchain dùng Android SDK/JDK tương thích. Không tự ép Java 21 cho Android Gradle nếu Flutter/AGP yêu cầu JDK khác.
- Backend JDK 21 LTS, Spring Boot 3.x phiên bản ổn định tương thích; Phát ghi java -version, Maven wrapper và Spring Boot version trong README. MySQL 8.x tương thích; khóa minor version khi setup.
- Ghi pubspec.lock đối với app; không thay dependency nếu chưa PR. Tích hợp firebase_core, firebase_auth; firebase_messaging sau P0. speech_to_text và flutter_tts do Đức đề xuất version, Thành gộp pubspec/Android config.
- Firebase project chỉ một project dùng chung cho dev; package ID Android do Thành/Phát xác nhận. Không commit service account key. Firebase Android config client không thay thế server credential; xem xét quyền truy cập trước khi public repo.
- AI provider: chưa chốt. Đề xuất Gemini API nếu nhóm xác nhận key, quota và điều khoản; thiết lập interface ConversationAiService, không phụ thuộc provider cứng từ UI. Không bật billing tự động.
- Base URLs môi trường bằng cấu hình: Android emulator http://10.0.2.2:8080/api/v1; điện thoại thật dùng địa chỉ LAN server được team cấp; HTTP chỉ debug trong mạng dev, deployment dùng HTTPS. Không phát hành app với debug cleartext hoặc máy chủ localhost.
- Backend secrets qua environment variables; cung cấp .env.example với placeholders (không chứa secrets).
- MySQL schema version rõ, apply bằng SQL kiểm soát; ddl-auto=validate khi đã apply. Không thêm Flyway/Docker nếu nhóm chưa đồng ý.

## Không dùng trong giai đoạn 1
Web/iOS, BLoC/GetX/Riverpod song song Provider, GoRouter song song Navigator, Firestore trùng dữ liệu MySQL, JWT tự phát hành, microservices, Redis/Kafka/Kubernetes, AI model tự huấn luyện, thanh toán.
