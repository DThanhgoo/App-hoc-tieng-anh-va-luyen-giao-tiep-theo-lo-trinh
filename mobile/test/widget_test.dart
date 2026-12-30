import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/app.dart';
import 'package:roadmap/core/config/app_config.dart';

void main() {
  testWidgets('App smoke test loads successfully', (WidgetTester tester) async {
    final config = AppConfig.dev();

    await tester.pumpWidget(EnglishLearningApp(config: config));
    await tester.pumpAndSettle();

    expect(find.text('Đăng nhập'), findsWidgets);
  });
}
