import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Chuỗi ngày học',
      body: Center(
        child: Text(
          'Màn hình Chuỗi ngày học (Streak) [Nguyễn Doãn Thành - FE-12]',
        ),
      ),
    );
  }
}
