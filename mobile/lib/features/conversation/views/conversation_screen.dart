import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/scenario_models.dart';
import '../repositories/conversation_repository.dart';
import '../repositories/mock_conversation_repository.dart';
import '../repositories/remote_conversation_repository.dart';
import '../viewmodels/conversation_hub_viewmodel.dart';
import '../widgets/conversation_bubble.dart';

class ConversationScreen extends StatefulWidget {
  final ConversationRepository? repository;
  final bool useMockData;

  const ConversationScreen({
    super.key,
    this.repository,
    this.useMockData = kUseMockConversationData,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final ConversationHubViewModel _viewModel;
  String? _loadedLevel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userLevel = _readUserLevel(context);

    if (!_initialized) {
      final repo = _resolveRepository(context);
      _viewModel = ConversationHubViewModel(repository: repo);
      _initialized = true;
      _loadedLevel = userLevel;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewModel.loadScenarios(level: userLevel);
        }
      });
    } else if (_loadedLevel != userLevel) {
      _loadedLevel = userLevel;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewModel.loadScenarios(level: userLevel);
        }
      });
    }
  }

  ConversationRepository _resolveRepository(BuildContext context) {
    if (widget.repository != null) return widget.repository!;
    if (widget.useMockData) return MockConversationRepository();
    final apiClient = Provider.of<ApiClient>(context, listen: false);
    return RemoteConversationRepository(apiClient: apiClient);
  }

  String? _readUserLevel(BuildContext context) {
    try {
      return Provider.of<AuthViewModel>(
        context,
        listen: false,
      ).currentUser?.level;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openScenarioPicker(BuildContext context) {
    final scenarios = _viewModel.scenarios;
    if (scenarios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chưa có kịch bản khả dụng. Vui lòng tải lại danh sách.',
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chọn kịch bản giao tiếp',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: scenarios.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final scenario = scenarios[index];
                      return _ScenarioCard(
                        scenario: scenario,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _openScenario(scenario.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openScenario(int scenarioId) {
    Navigator.pushNamed(
      context,
      AppRoutes.scenario,
      arguments: ScenarioRouteArgs(scenarioId: scenarioId),
    );
  }

  void _openAiTutor({int? scenarioId}) {
    Navigator.pushNamed(
      context,
      AppRoutes.aiTutor,
      arguments: AiTutorRouteArgs(scenarioId: scenarioId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final levelText = formatLevelLabel(_loadedLevel);

    return ChangeNotifierProvider<ConversationHubViewModel>.value(
      value: _viewModel,
      child: AppScaffold(
        title: 'Luyện giao tiếp',
        centerTitle: false,
        actions: [
          if (levelText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    levelText,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
        body: Consumer<ConversationHubViewModel>(
          builder: (context, viewModel, _) {
            return RefreshIndicator(
              onRefresh: () => viewModel.loadScenarios(level: _loadedLevel),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (widget.useMockData) const MockModeBanner(),
                  Text(
                    'Chế độ luyện tập',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ModeCard(
                    icon: Icons.menu_book_outlined,
                    iconBackground: AppColors.secondaryContainer,
                    iconColor: AppColors.onSecondaryContainer,
                    title: 'Hội thoại theo kịch bản',
                    subtitle: 'Scripted Conversation • Có gợi ý câu',
                    description: 'Nhập vai theo từng bước với lời thoại thực tế, gợi ý tiếng Việt và nghe phát âm mẫu.',
                    button: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.tonalIcon(
                        onPressed: viewModel.scenarios.isNotEmpty
                            ? () => _openScenarioPicker(context)
                            : null,
                        icon: const Icon(Icons.record_voice_over_outlined),
                        label: const Text('Chọn kịch bản'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryContainer,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ModeCard(
                    icon: Icons.smart_toy_outlined,
                    iconBackground: AppColors.primary,
                    iconColor: Colors.white,
                    highlighted: true,
                    badge: 'Linh hoạt',
                    title: 'Hội thoại với AI',
                    subtitle: 'AI Conversation • Tự nhiên',
                    description: 'Trò chuyện tự do bằng giọng nói hoặc văn bản cùng trợ lý AI theo trình độ hiện tại của bạn.',
                    button: PrimaryButton(
                      text: 'Bắt đầu trò chuyện AI',
                      icon: Icons.mic_none_rounded,
                      onPressed: () => _openAiTutor(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Tình huống theo trình độ',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (viewModel.status == ConversationHubStatus.success)
                        Text(
                          '${viewModel.scenarios.length} kịch bản',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildScenarioSection(context, viewModel),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 2,
          onDestinationSelected: (index) {
            final route = switch (index) {
              0 => AppRoutes.home,
              1 => AppRoutes.roadmap,
              3 => AppRoutes.profile,
              _ => null,
            };
            if (route != null) {
              Navigator.pushNamed(context, route);
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Lộ trình',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum),
              label: 'Giao tiếp',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Cá nhân',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScenarioSection(
    BuildContext context,
    ConversationHubViewModel viewModel,
  ) {
    switch (viewModel.status) {
      case ConversationHubStatus.initial:
      case ConversationHubStatus.loading:
        return const Card(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: LoadingView(message: 'Đang tải danh sách tình huống...'),
          ),
        );
      case ConversationHubStatus.error:
        return Card(
          child: ErrorView(
            message:
                viewModel.errorMessage ?? 'Không thể tải danh sách tình huống.',
            onRetry: () => viewModel.loadScenarios(level: _loadedLevel),
          ),
        );
      case ConversationHubStatus.empty:
        return Card(
          child: EmptyView(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Chưa có tình huống phù hợp',
            message: _loadedLevel != null
                ? 'Hiện chưa có kịch bản giao tiếp cho trình độ $_loadedLevel.'
                : 'Danh sách kịch bản hiện đang trống.',
            action: PrimaryButton(
              text: 'Tải lại',
              icon: Icons.refresh_rounded,
              width: 180,
              onPressed: () => viewModel.loadScenarios(level: _loadedLevel),
            ),
          ),
        );
      case ConversationHubStatus.success:
        return Column(
          children: viewModel.scenarios
              .map(
                (scenario) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ScenarioCard(
                    scenario: scenario,
                    onTap: () => _openScenario(scenario.id),
                  ),
                ),
              )
              .toList(),
        );
    }
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String description;
  final Widget button;
  final String? badge;
  final bool highlighted;

  const _ModeCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.button,
    this.badge,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: highlighted ? AppColors.primary : AppColors.outline,
          width: highlighted ? 1.5 : 0.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                badge!,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.subtext,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            button,
          ],
        ),
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  final ScenarioSummary scenario;
  final VoidCallback onTap;

  const _ScenarioCard({required this.scenario, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          scenario.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (scenario.level.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Kịch bản • ${scenario.level}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (scenario.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        scenario.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: AppColors.subtext),
            ],
          ),
        ),
      ),
    );
  }
}
