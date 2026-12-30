import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_scaffold.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Lesson Screen
class LessonScreen extends StatelessWidget {
  final int lessonId;

  const LessonScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Chi tiết bài học #$lessonId',
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text('Nội dung bài học #$lessonId [Nguyễn Cao Trí]'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.quiz,
                  arguments: LessonRouteArgs(lessonId: lessonId),
                );
              },
              child: const Text('Làm bài Quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
