import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(duc): Võ Thiên Đức chịu trách nhiệm phát triển đầy đủ Scenario Screen
class ScenarioScreen extends StatelessWidget {
  final int scenarioId;

  const ScenarioScreen({super.key, required this.scenarioId});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Kịch bản giao tiếp #$scenarioId',
      body: Center(
        child: Text('Kịch bản giao tiếp #$scenarioId [Võ Thiên Đức]'),
      ),
    );
  }
}
