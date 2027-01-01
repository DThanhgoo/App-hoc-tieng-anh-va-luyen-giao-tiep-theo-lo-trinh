import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/features/streak/models/streak.dart';
import 'package:roadmap/features/streak/repositories/streak_repository.dart';
import 'package:roadmap/features/streak/viewmodels/streak_viewmodel.dart';

void main() {
  group('Streak', () {
    test('parses server values and an ISO calendar date', () {
      final streak = Streak.fromJson({
        'currentDays': 7,
        'longestDays': 14,
        'lastStudyDate': '2027-01-02',
      });

      expect(streak.currentDays, 7);
      expect(streak.longestDays, 14);
      expect(streak.lastStudyDate, DateTime(2027, 1, 2));
    });

    test('accepts zero values and a missing last study date', () {
      final streak = Streak.fromJson({
        'currentDays': 0,
        'longestDays': 0,
        'lastStudyDate': null,
      });

      expect(streak.currentDays, 0);
      expect(streak.lastStudyDate, isNull);
    });

    test('rejects negative values and malformed dates', () {
      expect(
        () => Streak.fromJson({
          'currentDays': -1,
          'longestDays': 0,
          'lastStudyDate': null,
        }),
        throwsFormatException,
      );
      expect(
        () => Streak.fromJson({
          'currentDays': 1,
          'longestDays': 1,
          'lastStudyDate': 'not-a-date',
        }),
        throwsFormatException,
      );
    });
  });

  test('view model loads, refreshes, and surfaces failures', () async {
    final repository = _FakeStreakRepository();
    final viewModel = StreakViewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, StreakStatus.loaded);
    expect(viewModel.isEmpty, isTrue);

    await viewModel.refresh();
    expect(repository.calls, 2);

    repository.failure = StateError('offline');
    await viewModel.refresh();
    expect(viewModel.status, StreakStatus.error);
    expect(viewModel.errorMessage, isNotEmpty);
  });
}

class _FakeStreakRepository implements StreakRepository {
  int calls = 0;
  Object? failure;

  @override
  Future<Streak> fetchStreak() async {
    calls++;
    if (failure case final error?) throw error;
    return const Streak(currentDays: 0, longestDays: 0, lastStudyDate: null);
  }
}
