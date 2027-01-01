import '../../../../core/network/api_client.dart';
import '../models/leaderboard_entry.dart';

abstract interface class LeaderboardRepository {
  Future<List<LeaderboardEntry>> fetchEntries();
}

class ApiLeaderboardRepository implements LeaderboardRepository {
  final ApiClient _apiClient;

  const ApiLeaderboardRepository(this._apiClient);

  @override
  Future<List<LeaderboardEntry>> fetchEntries() async {
    final response = await _apiClient.get('/leaderboard');
    if (response is! Map<String, dynamic> || response['items'] is! List) {
      throw const FormatException('Invalid leaderboard response.');
    }
    return (response['items'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid leaderboard entry.');
          }
          return LeaderboardEntry.fromJson(item);
        })
        .toList(growable: false);
  }
}
