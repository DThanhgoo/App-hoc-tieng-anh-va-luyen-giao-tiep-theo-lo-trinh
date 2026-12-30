import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(duc): Võ Thiên Đức chịu trách nhiệm phát triển đầy đủ AI Tutor Screen
class AiTutorScreen extends StatelessWidget {
  final int? scenarioId;

  const AiTutorScreen({super.key, this.scenarioId});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Hội thoại AI Tutor',
      body: Center(
        child: Text(
          'Màn hình AI Tutor (Scenario #${scenarioId ?? "Tự do"}) [Võ Thiên Đức]',
        ),
      ),
    );
  }
}
