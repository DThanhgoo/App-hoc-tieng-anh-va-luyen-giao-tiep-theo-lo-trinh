import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(duc): Võ Thiên Đức chịu trách nhiệm phát triển đầy đủ Listening Module
class ListeningScreen extends StatelessWidget {
  final int lessonId;

  const ListeningScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Luyện nghe #$lessonId',
      body: Center(
        child: Text('Màn hình Luyện nghe bài học #$lessonId [Võ Thiên Đức]'),
      ),
    );
  }
}
