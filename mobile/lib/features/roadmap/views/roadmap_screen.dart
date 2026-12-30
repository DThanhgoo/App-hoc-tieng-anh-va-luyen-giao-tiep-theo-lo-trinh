import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_scaffold.dart';

// TODO(tri): Nguyễn Cao Trí chịu trách nhiệm phát triển đầy đủ Roadmap Screen
class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Lộ trình học tập',
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Card(
            child: ListTile(
              title: Text('Bài 1: Introductions'),
              subtitle: Text('Trạng thái: AVAILABLE'),
              trailing: Icon(Icons.play_arrow_rounded),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.lesson,
                arguments: const LessonRouteArgs(lessonId: 1),
              );
            },
            child: const Text('Vào học Bài 1 (Demo Route)'),
          ),
        ],
      ),
    );
  }
}
