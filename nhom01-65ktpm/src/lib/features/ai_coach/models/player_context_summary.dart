/// Bản tóm tắt ngữ cảnh thực tế của cầu thủ từ các bảng Supabase.
class PlayerContextSummary {
  final String position;
  final String preferredFoot;
  final String clubTeam;
  final double? latestBmi;
  final int? readinessScore;
  final double? sleepHours;
  final List<String> activeInjuries;
  final int recentMatchesCount;
  final double? avgMatchRating;
  final int totalGoals;
  final int totalAssists;
  final String? latestFormation;
  final int weeklyDrillMinutes;

  const PlayerContextSummary({
    this.position = 'Tiền đạo',
    this.preferredFoot = 'Chân phải',
    this.clubTeam = 'FC Baller',
    this.latestBmi,
    this.readinessScore,
    this.sleepHours,
    this.activeInjuries = const [],
    this.recentMatchesCount = 0,
    this.avgMatchRating,
    this.totalGoals = 0,
    this.totalAssists = 0,
    this.latestFormation,
    this.weeklyDrillMinutes = 0,
  });

  bool get hasActiveInjury => activeInjuries.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'position': position,
      'preferred_foot': preferredFoot,
      'club_team': clubTeam,
      'latest_bmi': latestBmi,
      'readiness_score': readinessScore,
      'sleep_hours': sleepHours,
      'active_injuries': activeInjuries,
      'recent_matches_count': recentMatchesCount,
      'avg_match_rating': avgMatchRating,
      'total_goals': totalGoals,
      'total_assists': totalAssists,
      'latest_formation': latestFormation,
      'weekly_drill_minutes': weeklyDrillMinutes,
    };
  }
}
