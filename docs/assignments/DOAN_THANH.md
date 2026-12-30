# Phân công – Nguyễn Doãn Thành

Branch: `feature/doan-thanh-core-auth`.

Phạm vi: mobile/lib/core/, main.dart, app.dart, pubspec.yaml, android/, auth/home/profile/streak/notification/leaderboard features; shared test/assets & routes.

Bạn là Frontend Lead, người khởi tạo Flutter duy nhất. Trước khi code chức năng, dùng prompt bootstrap riêng và merge skeleton. Chịu trách nhiệm shared file và phối hợp kiểm tra build; không lấy module của Trí/Đức làm thay khi chưa thống nhất.

| ID | Task | Priority | Acceptance | Dependency |
|---|---|---|---|---|
| FE-01 | Khởi tạo Flutter Android | P0 | Flutter stable pinned, Android target duy nhất, emulator/device chạy starter, lockfile commit. | Docs approved |
| FE-02 | MVVM + feature-first skeleton | P0 | Core/feature directories, app entry, 1 MaterialApp, no duplicated skeleton. | FE-01 |
| FE-03 | Theme và shared widgets | P0 | Theme Material 3, error/loading/empty widgets, UI guideline, mobile không overflow. | FE-02 |
| FE-04 | Navigation và auth gate | P0 | Navigator routes, shared args, signed-out/level selection redirects; module export hooks. | FE-02 |
| FE-05 | Dio + Provider core | P0 | Base URL config, auth token interceptor, typed errors, mock explicit, provider registration. | FE-02, API contract |
| FE-06 | Firebase cấu hình Auth | P0 | Android app config được duyệt, SDK init, Firebase auth state, kiểm thử thật có project. | FE-01, Firebase project |
| FE-07 | Đăng ký, đăng nhập, reset | P0 | Email/password thật, validate, logout, reset; sync /me. | FE-05, FE-06, BE-04 |
| FE-08 | Home | P0 | Home có route học/giao tiếp/progress, loading/error, không tạo dữ liệu fake ngầm. | FE-03, FE-04, BE-08 |
| FE-09 | Hồ sơ cá nhân | P0 | GET/PATCH /me, tên/mục tiêu sửa và reload vẫn còn. | FE-07, BE-04 |
| FE-10 | Tích hợp + APK | P0 | Merge P0, analyze/test, Android demo E2E + APK, báo trạng thái 21 chức năng. | All P0 FE/BE |
| FE-11 | Google sign-in | P1 | Success/cancel/error; sync Firebase UID profile. | FE-06 |
| FE-12 | Streak | P1 | Server streak chính xác, UI reload. | BE-13 |
| FE-13 | Nhắc học | P1 | Opt-in permission/FCM token lifecycle, thử nhận push. | BE-14 |
| FE-14 | Leaderboard | P1 | Hiển thị rank theo API, loading/error; riêng tư. | BE-13 |

## Gate
Đọc AGENTS.md và các docs liên quan. Bắt đầu đúng task ID, chạy test/build, báo diff và blocker. Không nhận task của thành viên khác; yêu cầu review khi sửa shared code.
