import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';

import 'package:provider/provider.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';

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
    return AppScaffold(
      showAppBar: false,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'English Roadmap • Thiết lập ban đầu',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cá nhân hóa lộ trình',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Chọn mục tiêu học hằng ngày và xác định trình độ tiếng Anh phù hợp với bạn.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Text(
            '1. Mục tiêu học mỗi ngày',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final goal in {10, 15, 20, 30, minutes})
                _GoalChoice(
                  minutes: goal,
                  selected: goal == minutes,
                  onTap: () => setState(() => minutes = goal),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            '2. Chọn cách bắt đầu',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.quiz_outlined,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Làm bài kiểm tra đầu vào',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '20 câu trắc nghiệm • Khoảng 5 phút',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (recommended) const _RecommendationBadge(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Đánh giá nhanh ngữ pháp và từ vựng để gợi ý cấp độ A1, A2 hoặc B1.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    text: 'Bắt đầu kiểm tra',
                    icon: Icons.play_arrow_rounded,
                    onPressed: auth.isLoading ? null : test,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Hoặc tự chọn trình độ hiện tại',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Bạn có thể thay đổi trình độ bất cứ lúc nào.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final item in levels.entries)
                  ListTile(
                    selected: item.key == level,
                    selectedTileColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    leading: CircleAvatar(
                      backgroundColor: item.key == level
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.surfaceContainerLow,
                      foregroundColor: item.key == level
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                      child: Text(item.key),
                    ),
                    title: Text(item.value.split(' • ').first),
                    subtitle: Text(item.value.split(' • ').last),
                    trailing: Icon(
                      item.key == level
                          ? Icons.check_circle
                          : Icons.chevron_right,
                    ),
                    onTap: () => setState(() {
                      level = item.key;
                      recommended = false;
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (auth.status == AuthStatus.error)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Chưa lưu được. Hãy kiểm tra kết nối rồi thử lại.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              PrimaryButton(
                text: 'Xác nhận lộ trình',
                isLoading: auth.isLoading,
                onPressed: level == null ? null : save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalChoice extends StatelessWidget {
  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  const _GoalChoice({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? theme.colorScheme.primaryContainer : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text('$minutes phút', style: theme.textTheme.titleSmall),
              ),
              if (minutes == 15)
                Text('Đề xuất', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendationBadge extends StatelessWidget {
  const _RecommendationBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          'Khuyến dùng',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
