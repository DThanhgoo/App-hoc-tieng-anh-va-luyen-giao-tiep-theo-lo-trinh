import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';

import 'package:provider/provider.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/repositories/stub_auth_repository.dart';
import '../../roadmap/views/learning_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int minutes = 15;
  String? level;
  bool recommended = false;
  static const levels = {
    'A1': 'Cơ bản • Chào hỏi, giới thiệu',
    'A2': 'Sơ trung cấp • Giao tiếp hằng ngày',
    'B1': 'Trung cấp • Trình bày ý kiến',
  };
  @override
  void initState() {
    super.initState();
    minutes = context.read<AuthViewModel>().currentUser?.dailyGoalMinutes ?? 15;
  }

  Future<void> test() async {
    final result = await Navigator.pushNamed(context, AppRoutes.placement);
    if (mounted && result is String) {
      setState(() {
        level = result;
        recommended = true;
      });
    }
  }

  Future<void> save() async {
    final auth = context.read<AuthViewModel>();
    if (auth.isLoading || level == null) return;
    // AuthGate tự chuyển sang trang chủ khi hồ sơ có trình độ.
    await auth.updateLearningProfile(
      level: level!,
      source: recommended ? 'PLACEMENT' : 'SELF_SELECTED',
      dailyGoalMinutes: minutes,
    );
    if (mounted &&
        auth.isAuthenticated &&
        auth.currentUser?.level == level &&
        Navigator.canPop(context)) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final stub = context.read<AuthRepository?>() is StubAuthRepository;
    return AppScaffold(
      title: 'Thiết lập lộ trình',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StudyHeader('Bạn muốn học bao lâu?', 'MỤC TIÊU MỖI NGÀY'),
          Wrap(
            spacing: 8,
            children: [
              for (final n in {10, 15, 20, 30, minutes})
                ChoiceChip(
                  label: Text('$n phút'),
                  selected: n == minutes,
                  onSelected: (_) => setState(() => minutes = n),
                ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Kiểm tra đầu vào • 20 câu',
            onPressed: auth.isLoading ? null : test,
          ),
          const SizedBox(height: 24),
          Text(
            recommended ? 'Đề xuất cho bạn • $level' : 'Hoặc tự chọn trình độ',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final item in levels.entries)
            Card(
              child: ListTile(
                selected: item.key == level,
                leading: CircleAvatar(child: Text(item.key)),
                title: Text(item.value),
                trailing: Icon(
                  item.key == level
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
                onTap: () => setState(() {
                  level = item.key;
                  recommended = false;
                }),
              ),
            ),
          if (stub)
            const Text(
              'Dữ liệu demo cục bộ — chưa kết nối máy chủ. Trình độ chỉ lưu trong phiên này.',
            ),
          if (auth.status == AuthStatus.error)
            const Text('Chưa lưu được. Hãy kiểm tra kết nối rồi thử lại.'),
          const SizedBox(height: 16),
          PrimaryButton(
            text: stub ? 'Tiếp tục bản demo' : 'Xác nhận trình độ',
            isLoading: auth.isLoading,
            onPressed: level == null ? null : save,
          ),
        ],
      ),
    );
  }
}
