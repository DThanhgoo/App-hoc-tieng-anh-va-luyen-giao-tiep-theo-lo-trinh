import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Quiz Screen
class QuizScreen extends StatelessWidget {
  final int lessonId;

  const QuizScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Bài tập Quiz #$lessonId',
      body: Center(
        child: Text('Quiz Screen cho bài học #$lessonId [Nguyễn Cao Trí]'),
      ),
    );
  }
}
