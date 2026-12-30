import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Placement Test Screen
class PlacementScreen extends StatelessWidget {
  const PlacementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Kiểm tra đầu vào',
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'Màn hình kiểm tra đầu vào (Placement Test)\n[Nguyễn Cao Trí sẽ phát triển ở task tiếp theo]',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
