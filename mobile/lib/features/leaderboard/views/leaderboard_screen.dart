import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Bảng xếp hạng',
      body: Center(
        child: Text('Màn hình Bảng xếp hạng [Nguyễn Doãn Thành - FE-14]'),
      ),
    );
  }
}
