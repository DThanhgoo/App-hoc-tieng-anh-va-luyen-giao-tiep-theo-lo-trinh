import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/core/widgets/empty_view.dart';
import 'package:roadmap/core/widgets/error_view.dart';
import 'package:roadmap/core/widgets/loading_view.dart';
import 'package:roadmap/core/widgets/primary_button.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  group('Shared Widgets Tests', () {
    testWidgets(
      'PrimaryButton renders text and triggers callback when tapped',
      (tester) async {
        bool tapped = false;

        await tester.pumpWidget(
          buildTestableWidget(
            PrimaryButton(text: 'Bắt đầu', onPressed: () => tapped = true),
          ),
        );

        expect(find.text('Bắt đầu'), findsOneWidget);
        await tester.tap(find.text('Bắt đầu'));
        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'PrimaryButton displays CircularProgressIndicator when isLoading is true',
      (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            PrimaryButton(text: 'Bắt đầu', isLoading: true, onPressed: () {}),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Bắt đầu'), findsNothing);
      },
    );

    testWidgets('LoadingView renders indicator and message', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(const LoadingView(message: 'Đang tải bài học...')),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Đang tải bài học...'), findsOneWidget);
    });

    testWidgets('ErrorView renders error message and retry button', (
      tester,
    ) async {
      bool retried = false;

      await tester.pumpWidget(
        buildTestableWidget(
          ErrorView(
            message: 'Không có kết nối mạng',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Đã xảy ra lỗi'), findsOneWidget);
      expect(find.text('Không có kết nối mạng'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      expect(retried, isTrue);
    });

    testWidgets('EmptyView renders title and icon', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const EmptyView(
            title: 'Chưa có bài học nào',
            message: 'Hãy quay lại sau nhé!',
          ),
        ),
      );

      expect(find.text('Chưa có bài học nào'), findsOneWidget);
      expect(find.text('Hãy quay lại sau nhé!'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });
  });
}
