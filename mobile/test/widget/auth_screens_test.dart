import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/auth/views/forgot_password_screen.dart';
import 'package:roadmap/features/auth/views/login_screen.dart';
import 'package:roadmap/features/auth/views/register_screen.dart';

void main() {
  testWidgets('login offers Google sign-in', (tester) async {
    await tester.pumpWidget(_testApp(const LoginScreen()));

    expect(find.text('Đăng nhập bằng Google'), findsOneWidget);
  });

  testWidgets('login validates empty email and password', (tester) async {
    await tester.pumpWidget(_testApp(const LoginScreen()));
    await tester.ensureVisible(find.text('Đăng nhập'));
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pump();

    expect(find.text('Vui lòng nhập email.'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);
  });

  testWidgets('registration rejects mismatched passwords', (tester) async {
    await tester.pumpWidget(_testApp(const RegisterScreen()));
    await tester.enterText(find.byKey(const Key('register-name')), 'Test User');
    await tester.enterText(
      find.byKey(const Key('register-email')),
      'test@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'secure123',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm-password')),
      'secure456',
    );
    await tester.ensureVisible(find.text('Đăng ký'));
    await tester.tap(find.text('Đăng ký'));
    await tester.pump();

    expect(find.text('Mật khẩu xác nhận chưa khớp.'), findsOneWidget);
  });

  testWidgets('password reset requires a valid email address', (tester) async {
    await tester.pumpWidget(_testApp(const ForgotPasswordScreen()));
    await tester.enterText(find.byKey(const Key('reset-email')), 'invalid');
    await tester.ensureVisible(find.text('Gửi liên kết đặt lại mật khẩu'));
    await tester.tap(find.text('Gửi liên kết đặt lại mật khẩu'));
    await tester.pump();

    expect(find.text('Vui lòng nhập địa chỉ email hợp lệ.'), findsOneWidget);
  });
}

Widget _testApp(Widget screen) {
  final viewModel = AuthViewModel(StubAuthRepository());
  return ChangeNotifierProvider<AuthViewModel>.value(
    value: viewModel,
    child: MaterialApp(home: screen),
  );
}
