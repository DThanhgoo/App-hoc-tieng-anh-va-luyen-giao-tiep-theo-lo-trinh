import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Progress Screen
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Tiến độ học tập',
      body: Center(child: Text('Màn hình Tiến độ học tập [Nguyễn Cao Trí]')),
    );
  }
}
