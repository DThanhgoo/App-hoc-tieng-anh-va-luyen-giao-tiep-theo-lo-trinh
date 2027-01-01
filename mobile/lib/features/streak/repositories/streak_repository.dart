import '../../../../core/network/api_client.dart';
import '../models/streak.dart';

abstract interface class StreakRepository {
  Future<Streak> fetchStreak();
}

class ApiStreakRepository implements StreakRepository {
  final ApiClient _apiClient;

  const ApiStreakRepository(this._apiClient);

  @override
  Future<Streak> fetchStreak() async {
    final response = await _apiClient.get('/me/streak');
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Invalid streak response.');
    }
    return Streak.fromJson(response);
  }
}
