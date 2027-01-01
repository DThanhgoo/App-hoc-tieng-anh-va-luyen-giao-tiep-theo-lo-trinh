class Streak {
  final int currentDays;
  final int longestDays;
  final DateTime? lastStudyDate;

  const Streak({
    required this.currentDays,
    required this.longestDays,
    required this.lastStudyDate,
  });

  factory Streak.fromJson(Map<String, dynamic> json) {
    final currentDays = json['currentDays'];
    final longestDays = json['longestDays'];
    final lastStudyDate = json['lastStudyDate'];

    if (currentDays is! int ||
        longestDays is! int ||
        currentDays < 0 ||
        longestDays < 0 ||
        (lastStudyDate != null && lastStudyDate is! String)) {
      throw const FormatException('Invalid streak response.');
    }

    DateTime? parsedDate;
    if (lastStudyDate != null) {
      parsedDate = DateTime.tryParse(lastStudyDate);
      if (parsedDate == null) {
        throw const FormatException('Invalid streak date.');
      }
    }

    return Streak(
      currentDays: currentDays,
      longestDays: longestDays,
      lastStudyDate: parsedDate,
    );
  }
}
