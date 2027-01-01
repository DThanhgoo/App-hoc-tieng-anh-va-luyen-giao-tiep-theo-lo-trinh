class LeaderboardEntry {
  final int rank;
  final String displayName;
  final int points;

  const LeaderboardEntry({
    required this.rank,
    required this.displayName,
    required this.points,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    final rank = json['rank'];
    final displayName = json['displayName'];
    final points = json['points'];
    if (rank is! int ||
        rank <= 0 ||
        displayName is! String ||
        displayName.trim().isEmpty ||
        points is! int ||
        points < 0) {
      throw const FormatException('Invalid leaderboard entry.');
    }
    return LeaderboardEntry(
      rank: rank,
      displayName: displayName,
      points: points,
    );
  }
}
