import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Thông báo',
      body: Center(
        child: Text(
          'Màn hình Thông báo & Nhắc học [Nguyễn Doãn Thành - FE-13]',
        ),
      ),
    );
  }
}
