# Sprint 1 – mục tiêu trước Chủ Nhật 03/01/2027
Ngày 30/12: freeze baseline, review 21 scope và API, repo docs, Flutter/BE bootstrap song song. Trí chuẩn bị content fixture, Đức chuẩn bị scenario + kiểm tra mic/TTS, chưa tự init app.
Ngày 31/12: merge bootstrap sau chạy Flutter Android + Spring health + MySQL. Phát DB/Firebase/me/placement; Thành core/auth/home; Trí onboarding/roadmap/lesson từ contract/fake; Đức scenario/listening/speech.
Ngày 01/01: API thật lesson/quiz/progress/scenario/AI; FE tích hợp từng slice, ưu tiên vertical flow. Test end-to-end.
Ngày 02/01: buổi sáng hoàn thiện P0, trưa freeze tính năng, chiều/tối integration regression + APK. Chủ nhật demo.
P1 chỉ làm nếu P0 pass. Với 1 BE junior, cần nghiêm túc giảm scope hoặc thêm thời gian nếu API/AI credentials bị block; không giả Done. Giải pháp dự phòng script và mock có nhãn phát triển, không tính AI thật đạt.

## Critical path
Bootstrap -> Firebase + profile -> placement/choose -> roadmap -> lesson -> quiz -> save/progress -> unlock -> demo. Speech/script có thể chạy song song; AI cần key/provider và endpoint. FCM/streak/leaderboard sau.
## Gate/checklist
- [ ] Docs được Phát/Thành/Trí/Đức đọc và review contract.
- [ ] Repo + develop + 2 PR bootstrap, Flutter stable pinned, Java/Maven pinned, Android package ID agreed.
- [ ] Firebase project/dev Auth config, BE verifies token; no credentials in Git.
- [ ] MySQL schema & seed A1/A2/B1, health, sample REST fixtures khớp.
- [ ] Auth profile/placement/self-select/roadmap/quiz/progress E2E.
- [ ] Listening + script + mic + TTS real Android test.
- [ ] AI thật response hoặc ghi blocker rõ. Không đánh dấu AI đã xong chỉ vì script.
- [ ] APK debug/release demo phù hợp; build/test outputs, 14 feature status.
- [ ] Quét secrets, Git link public khi trưởng nhóm duyệt, ảnh minh họa + mô tả.
