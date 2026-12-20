import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../main.dart';
import '../models/player_context_summary.dart';

/// Đọc chỉ số ngữ cảnh cầu thủ (chỉ đọc) từ các bảng Supabase hiện có.
/// Mỗi truy vấn bọc try/catch riêng để an toàn ngay cả khi bảng chưa tạo.
class PlayerContextAggregator {
  final SupabaseClient? _client;

  PlayerContextAggregator({SupabaseClient? client})
      : _client = client ?? _tryDefaultClient();

  static SupabaseClient? _tryDefaultClient() {
    try {
      return Supabase.instance.isInitialized ? supabase : null;
    } catch (_) {
      return null;
    }
  }

  Future<PlayerContextSummary> loadForUser(String userId) async {
    final client = _client;
    if (client == null || userId.trim().isEmpty) {
      return const PlayerContextSummary();
    }

    String position = 'Tiền đạo';
    String preferredFoot = 'Chân phải';
    String clubTeam = 'FC Baller';
    double? latestBmi;
    int? readinessScore;
    double? sleepHours;
    List<String> activeInjuries = const [];
    String? latestFormation;
    int recentMatchesCount = 0;
    double? avgMatchRating;
    int totalGoals = 0;
    int totalAssists = 0;
    int weeklyDrillMinutes = 0;

    // 1. Hồ sơ cầu thủ
    try {
      final profile = await client
          .from('player_profiles')
          .select('position, preferred_foot, club_team')
          .eq('id', userId)
          .maybeSingle();
      if (profile != null) {
        position = profile['position']?.toString() ?? position;
        preferredFoot = profile['preferred_foot']?.toString() ?? preferredFoot;
        clubTeam = profile['club_team']?.toString() ?? clubTeam;
      }
    } catch (_) {}

    // 2. Chỉ số cơ thể gần nhất
    try {
      final rows = await client
          .from('body_metric_logs')
          .select('weight_kg, height_cm, readiness_score, sleep_hours')
          .eq('user_id', userId)
          .order('recorded_date', ascending: false)
          .order('id', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        final row = rows.first;
        final w = (row['weight_kg'] as num?)?.toDouble() ?? 0;
        final h = (row['height_cm'] as num?)?.toDouble() ?? 0;
        if (w > 0 && h > 0) {
          latestBmi = w / ((h / 100) * (h / 100));
        }
        readinessScore = (row['readiness_score'] as num?)?.toInt();
        sleepHours = (row['sleep_hours'] as num?)?.toDouble();
      }
    } catch (_) {}

    // 3. Chấn thương đang hồi phục
    try {
      final rows = await client
          .from('injury_logs')
          .select('title, body_part, severity')
          .eq('user_id', userId)
          .eq('status', 'Đang hồi phục')
          .order('injured_date', ascending: false);
      activeInjuries = rows
          .map((row) =>
              '${row['title'] ?? ''} (${row['body_part'] ?? ''} - ${row['severity'] ?? ''})')
          .toList();
    } catch (_) {}

    // 4. Sơ đồ chiến thuật mới nhất
    try {
      final rows = await client
          .from('tactical_boards')
          .select('match_format, formation')
          .eq('user_id', userId)
          .order('updated_at', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        final row = rows.first;
        latestFormation =
            '${row['match_format'] ?? '7v7'} ${row['formation'] ?? '2-3-1'}';
      }
    } catch (_) {}

    // 5. Phong độ tối đa 10 trận gần nhất
    try {
      final rows = await client
          .from('match_journals')
          .select('rating, goals, assists')
          .eq('user_id', userId)
          .order('date', ascending: false)
          .limit(10);
      recentMatchesCount = rows.length;
      if (rows.isNotEmpty) {
        double ratingSum = 0;
        int ratedCount = 0;
        for (final row in rows) {
          totalGoals += (row['goals'] as num?)?.toInt() ?? 0;
          totalAssists += (row['assists'] as num?)?.toInt() ?? 0;
          final r = (row['rating'] as num?)?.toDouble();
          if (r != null) {
            ratingSum += r;
            ratedCount++;
          }
        }
        if (ratedCount > 0) avgMatchRating = ratingSum / ratedCount;
      }
    } catch (_) {}

    // 6. Phút tập drill 7 ngày gần nhất
    try {
      final since =
          DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
      final rows = await client
          .from('training_drills_sessions')
          .select('duration_minutes')
          .eq('user_id', userId)
          .gte('created_at', since);
      for (final row in rows) {
        weeklyDrillMinutes += (row['duration_minutes'] as num?)?.toInt() ?? 0;
      }
    } catch (_) {}

    return PlayerContextSummary(
      position: position,
      preferredFoot: preferredFoot,
      clubTeam: clubTeam,
      latestBmi: latestBmi,
      readinessScore: readinessScore,
      sleepHours: sleepHours,
      activeInjuries: activeInjuries,
      recentMatchesCount: recentMatchesCount,
      avgMatchRating: avgMatchRating,
      totalGoals: totalGoals,
      totalAssists: totalAssists,
      latestFormation: latestFormation,
      weeklyDrillMinutes: weeklyDrillMinutes,
    );
  }
}
