class UserProfile {
  final int id;
  final String displayName;
  final String email;
  final String? level;
  final int dailyGoalMinutes;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    this.level,
    required this.dailyGoalMinutes,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int? ?? 0,
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      level: json['level'] as String?,
      dailyGoalMinutes: json['dailyGoalMinutes'] as int? ?? 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'level': level,
      'dailyGoalMinutes': dailyGoalMinutes,
    };
  }

  UserProfile copyWith({
    int? id,
    String? displayName,
    String? email,
    String? level,
    int? dailyGoalMinutes,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      level: level ?? this.level,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    );
  }
}
