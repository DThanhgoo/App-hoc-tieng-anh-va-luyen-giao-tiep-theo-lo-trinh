import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Onboarding Screen
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authViewModel = context.watch<AuthViewModel>();

    return AppScaffold(
      title: 'Chào mừng bạn',
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.explore_outlined,
              size: 80,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Chọn trình độ của bạn',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Chọn trình độ ban đầu để ứng dụng đề xuất lộ trình phù hợp (A1 - B1).',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: 'Làm bài kiểm tra đầu vào (Placement Test)',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.placement);
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                await authViewModel.updateLearningProfile(
                  level: 'A1',
                  source: 'SELF_SELECTED',
                  dailyGoalMinutes: 15,
                );
              },
              child: const Text('Tự chọn trình độ A1 (Cơ bản)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                await authViewModel.updateLearningProfile(
                  level: 'A2',
                  source: 'SELF_SELECTED',
                  dailyGoalMinutes: 15,
                );
              },
              child: const Text('Tự chọn trình độ A2 (Sơ cấp)'),
            ),
          ],
        ),
      ),
    );
  }
}
