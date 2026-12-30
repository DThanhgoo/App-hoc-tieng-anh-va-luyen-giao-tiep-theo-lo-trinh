# Git workflow
main ổn định phục vụ demo; develop tích hợp. Bootstrap: Thành feature/bootstrap-flutter và Phát feature/bootstrap-backend từ cùng base docs. Merge qua PR về develop sau build, contract review. Sau đó mọi người checkout develop mới nhất và tạo branch:
- feature/tan-phat-backend
- feature/doan-thanh-core-auth
- feature/cao-tri-learning
- feature/thien-duc-conversation

Có thể tách branch theo task khi cần review nhanh, ví dụ feature/LR-03-roadmap. Không tạo 4 project Flutter. Không commit trực tiếp main/develop, không force push. Không reset/drop database. Không sửa code ngoài scope nếu chưa owner duyệt.
Trước task: git status, git branch --show-current, git fetch origin; cập nhật develop theo hướng dẫn nhóm chỉ khi working tree sạch, merge/rebase branch riêng theo quy tắc team, không rebase nhánh đã share.
Commit convention: feat(mobile): [LR-03] add roadmap view; fix(backend): [BE-08] enforce unlock; docs: update API contract.
PR: ID, acceptance, file scope, ảnh/demo, tests thực tế, blocker, API/schema changes. Owner review shared files: Thành (Flutter core/Android/pubspec), Phát (backend/schema/security). Conflict: không chọn ours/theirs toàn file; đọc cả hai diff, liên hệ chủ sở hữu. Không merge nếu tests lỗi nghiêm trọng.
Build gate: Flutter analyze + test + Android run/build; Backend Maven test + health + smoke API authenticated; git diff --check, scan secrets. Main chỉ nhận develop ổn định khi demo pass.
Khi nộp cuối kỳ giảng viên yêu cầu Git public. Trước khi đổi visibility cần kiểm tra history và secrets, credential rotate nếu từng lộ; chỉ trưởng nhóm thực hiện/cho phép. Không public repo ngay bằng AI nếu chưa yêu cầu.
