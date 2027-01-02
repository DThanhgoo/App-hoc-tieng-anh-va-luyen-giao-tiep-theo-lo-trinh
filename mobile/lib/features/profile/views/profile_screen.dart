import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_navigation_bar.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/models/user_profile.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../home/models/home_dashboard.dart';
import '../../home/viewmodels/home_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthViewModel>().loadProfile();
        context.read<HomeViewModel>().loadDashboard();
      }
    });
  }

  Future<void> _signOut() async {
    final authViewModel = context.read<AuthViewModel>();
    final signedOut = await authViewModel.signOut();
    if (!mounted) return;
    if (signedOut) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ??
                'Không thể đăng xuất. Vui lòng thử lại.',
          ),
        ),
      );
    }
  }

  Future<void> _editProfile(UserProfile user) {
    return showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final homeViewModel = context.watch<HomeViewModel>();
    final user = authViewModel.currentUser;

    return AppScaffold(
      showAppBar: false,
      bottomNavigationBar: const AppNavigationBar(selectedIndex: 3),
      body: authViewModel.isProfileLoading
          ? const LoadingView(message: 'Đang tải hồ sơ...')
          : user == null
          ? authViewModel.errorMessage != null
                ? ErrorView(
                    message: authViewModel.errorMessage!,
                    onRetry: authViewModel.loadProfile,
                  )
                : const EmptyView(
                    title: 'Chưa có hồ sơ',
                    message: 'Hồ sơ người dùng chưa được tải.',
                  )
          : _ProfileContent(
              user: user,
              errorMessage: authViewModel.errorMessage,
              isLoading: authViewModel.isLoading,
              learningProgress: homeViewModel.dashboard?.progress,
              isProgressLoading: homeViewModel.isLoading,
              progressError: homeViewModel.errorMessage,
              onProgressRetry: homeViewModel.loadDashboard,
              onRetry: authViewModel.loadProfile,
              onEdit: () => _editProfile(user),
              onSignOut: _signOut,
            ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserProfile user;
  final String? errorMessage;
  final bool isLoading;
  final ProgressSummary? learningProgress;
  final bool isProgressLoading;
  final String? progressError;
  final VoidCallback onProgressRetry;
  final VoidCallback onRetry;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;

  const _ProfileContent({
    required this.user,
    required this.errorMessage,
    required this.isLoading,
    required this.learningProgress,
    required this.isProgressLoading,
    required this.progressError,
    required this.onProgressRetry,
    required this.onRetry,
    required this.onEdit,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = user.displayName.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'English Roadmap',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.subtext,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hồ sơ & Cài đặt',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: name.isEmpty
                        ? const Icon(Icons.person_outline, color: Colors.white)
                        : Text(
                            name.characters.first.toUpperCase(),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'Chưa cập nhật tên' : name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email.isEmpty
                              ? 'Email chưa cập nhật'
                              : user.email,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.subtext,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.level == null
                              ? 'Chưa thiết lập trình độ'
                              : _levelLabel(user.level!),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chỉnh sửa hồ sơ',
                    onPressed: isLoading ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 12),
            _ProfileError(message: errorMessage!, onRetry: onRetry),
          ],
          const SizedBox(height: 20),
          Text('Thống kê học tập', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (learningProgress != null)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${learningProgress!.completedLessons}/${learningProgress!.totalLessons} bài học',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          '${learningProgress!.completionPercent.round()}%',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: learningProgress!.completionPercent / 100,
                      minHeight: 8,
                      color: AppColors.secondary,
                      backgroundColor: AppColors.mutedSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    if (isProgressLoading) ...[
                      const SizedBox(height: 8),
                      const LinearProgressIndicator(),
                    ],
                    if (progressError != null) ...[
                      const SizedBox(height: 8),
                      _ProfileError(
                        message: progressError!,
                        onRetry: onProgressRetry,
                      ),
                    ],
                  ],
                ),
              ),
            )
          else if (isProgressLoading)
            const Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
            )
          else
            _ProfileError(
              message: progressError ?? 'Không thể tải thống kê học tập.',
              onRetry: onProgressRetry,
            ),
          const SizedBox(height: 24),
          Text('Cài đặt học tập', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(
                Icons.timer_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Mục tiêu mỗi ngày'),
              subtitle: const Text('Thời lượng học hằng ngày'),
              trailing: Text(
                '${user.dailyGoalMinutes} phút',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              onTap: isLoading ? null : onEdit,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.local_fire_department_outlined),
                  title: const Text('Chuỗi ngày học'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.streak),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.leaderboard_outlined),
                  title: const Text('Bảng xếp hạng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.leaderboard),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Thông báo nhắc học'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Đăng xuất',
            isLoading: isLoading,
            onPressed: onSignOut,
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('English Roadmap', style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfile user;

  const _EditProfileDialog({required this.user});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.displayName);
    _goalController = TextEditingController(
      text: widget.user.dailyGoalMinutes.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final succeeded = await context.read<AuthViewModel>().updateProfile(
      displayName: _nameController.text.trim(),
      dailyGoalMinutes: int.parse(_goalController.text.trim()),
    );
    if (succeeded && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    return AlertDialog(
      title: const Text('Chỉnh sửa hồ sơ'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('profile-display-name'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Vui lòng nhập họ và tên.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('profile-daily-goal'),
                controller: _goalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Mục tiêu mỗi ngày (phút)',
                ),
                validator: (value) {
                  final minutes = int.tryParse(value?.trim() ?? '');
                  if (minutes == null || minutes <= 0) {
                    return 'Nhập số phút lớn hơn 0.';
                  }
                  return null;
                },
              ),
              if (authViewModel.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  authViewModel.errorMessage!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: authViewModel.isLoading
              ? null
              : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: authViewModel.isLoading ? null : _save,
          child: authViewModel.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Lưu'),
        ),
      ],
    );
  }
}

class _ProfileError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProfileError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.error),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}

String _levelLabel(String level) => switch (level) {
  'A1' => 'A1 Cơ bản',
  'A2' => 'A2 Sơ trung cấp',
  'B1' => 'B1 Trung cấp',
  _ => level,
};
