import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_scaffold.dart';

// TODO(duc): Võ Thiên Đức chịu trách nhiệm phát triển đầy đủ Conversation Module
class ConversationScreen extends StatelessWidget {
  const ConversationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Luyện giao tiếp',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.scenario,
                  arguments: const ScenarioRouteArgs(scenarioId: 1),
                );
              },
              child: const Text('Hội thoại theo kịch bản (Demo Route)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.aiTutor,
                  arguments: const AiTutorRouteArgs(),
                );
              },
              child: const Text('Hội thoại với AI Tutor (Demo Route)'),
            ),
          ],
        ),
      ),
    );
  }
}
