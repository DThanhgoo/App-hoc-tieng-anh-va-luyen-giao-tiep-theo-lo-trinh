import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/features/leaderboard/models/leaderboard_entry.dart';
import 'package:roadmap/features/leaderboard/repositories/leaderboard_repository.dart';
import 'package:roadmap/features/leaderboard/viewmodels/leaderboard_viewmodel.dart';

void main() {
  test('parses server-provided rank, display name, and points', () {
    final entry = LeaderboardEntry.fromJson({
      'rank': 2,
      'displayName': 'Minh Anh',
      'points': 150,
    });

    expect(entry.rank, 2);
    expect(entry.displayName, 'Minh Anh');
    expect(entry.points, 150);
  });

  test('rejects invalid rank, points, or an empty display name', () {
    expect(
      () => LeaderboardEntry.fromJson({
        'rank': 0,
        'displayName': 'Learner',
        'points': 1,
      }),
      throwsFormatException,
    );
    expect(
      () => LeaderboardEntry.fromJson({
        'rank': 1,
        'displayName': ' ',
        'points': 1,
      }),
      throwsFormatException,
    );
    expect(
      () => LeaderboardEntry.fromJson({
        'rank': 1,
        'displayName': 'Learner',
        'points': -1,
      }),
      throwsFormatException,
    );
  });

  test(
    'view model preserves server ordering and supports empty/error retry',
    () async {
      final repository = _FakeLeaderboardRepository();
      final viewModel = LeaderboardViewModel(repository);
      addTearDown(viewModel.dispose);

      await viewModel.load();
      expect(viewModel.status, LeaderboardStatus.loaded);
      expect(viewModel.entries, hasLength(2));
      expect(viewModel.entries.first.rank, 3);

      repository.entries = [];
      await viewModel.refresh();
      expect(viewModel.entries, isEmpty);

      repository.failure = StateError('offline');
      await viewModel.refresh();
      expect(viewModel.status, LeaderboardStatus.error);
      expect(viewModel.errorMessage, isNotEmpty);

      repository.failure = null;
      await viewModel.refresh();
      expect(viewModel.status, LeaderboardStatus.loaded);
    },
  );
}

class _FakeLeaderboardRepository implements LeaderboardRepository {
  List<LeaderboardEntry> entries = [
    const LeaderboardEntry(rank: 3, displayName: 'C', points: 90),
    const LeaderboardEntry(rank: 1, displayName: 'A', points: 120),
  ];
  Object? failure;

  @override
  Future<List<LeaderboardEntry>> fetchEntries() async {
    if (failure case final error?) throw error;
    return entries;
  }
}
