import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/app.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';

void main() {
  testWidgets('App smoke test loads successfully', (WidgetTester tester) async {
    final config = AppConfig.dev();

    await tester.pumpWidget(
      EnglishLearningApp(
        config: config,
        customAuthRepository: StubAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đăng nhập'), findsWidgets);
  });
}
