import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import '../models/analytics_model.dart';
import 'habit_service.dart';

/// Dịch vụ phân tích & tổng hợp dữ liệu thống kê phong độ cầu thủ
/// Tác giả: Nguyễn Hồng Thái (Phân hệ 5 - Thống kê & Nhắc lịch ra sân)
/// Dữ liệu liên kết trực tiếp thời gian thực với Supabase Cloud:
/// - habit_logs (Phân hệ 2 - Nguyễn Khắc Sỹ)
/// - training_drills_sessions (Phân hệ 3 - Bùi Đức Hiệp)
/// - match_journals (Phân hệ 4 - Hà Văn Phong)
class AnalyticsService {
  final SupabaseClient? _client;

  AnalyticsService({SupabaseClient? client})
      : _client = client ?? (Supabase.instance.isInitialized ? supabase : null);

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 1. Lấy Báo cáo tổng hợp phong độ & KPIs của cầu thủ
  Future<OverallSummaryReport> getOverallSummary(String userId) async {
    try {
      final client = _client;
      if (client != null && userId.isNotEmpty) {
        final now = DateTime.now();
        final startOfWeek = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday - 1));
        final startOfMonth = DateTime(now.year, now.month, 1);
        final startOfMonthStr = _formatDate(startOfMonth);

        // 1. Tổng phút tập luyện từ bảng training_drills_sessions (Phân hệ 3)
        int drillMinutesWeek = 0;
        int drillMinutesMonth = 0;
        int totalDrillSessions = 0;
        try {
          final drillData = await client
              .from('training_drills_sessions')
              .select('duration_minutes, created_at')
              .eq('user_id', userId);

          totalDrillSessions = drillData.length;
          for (final row in drillData) {
            final minutes = (row['duration_minutes'] as num?)?.toInt() ?? 0;
            final createdAt =
                DateTime.tryParse(row['created_at']?.toString() ?? '') ?? now;
            if (createdAt.isAfter(startOfWeek)) {
              drillMinutesWeek += minutes;
            }
            if (createdAt.isAfter(startOfMonth)) {
              drillMinutesMonth += minutes;
            }
          }
        } catch (e) {
          debugPrint('Lỗi tải drill sessions: $e');
        }

        // 2. Thống kê trận đấu từ bảng match_journals (Phân hệ 4)
        int matches = 0;
        int goals = 0;
        int assists = 0;
        double totalRating = 0.0;
        try {
          final matchData = await client
              .from('match_journals')
              .select('rating, goals, assists')
              .eq('user_id', userId);

          matches = matchData.length;
          for (final row in matchData) {
            goals += (row['goals'] as num?)?.toInt() ?? 0;
            assists += (row['assists'] as num?)?.toInt() ?? 0;
            totalRating += (row['rating'] as num?)?.toDouble() ?? 4.0;
          }
        } catch (e) {
          debugPrint('Lỗi tải match journals: $e');
        }

        final double avgRating = matches > 0 ? (totalRating / matches) : 5.0;

        // 3. Tỷ lệ kỷ luật & Streak từ bảng habit_logs (Phân hệ 2 - Nguyễn Khắc Sỹ)
        double disciplineRate = 0.0;
        int currentStreak = 0;
        int completedHabitsWeek = 0;
        int completedHabitsMonth = 0;
        bool hasHabitLogs = false;

        try {
          final habitLogs = await client
              .from('habit_logs')
              .select('date, is_completed')
              .eq('user_id', userId);

          if (habitLogs.isNotEmpty) {
            hasHabitLogs = true;
            // Lọc các bản ghi trong tháng này
            final monthLogs = habitLogs.where((r) {
              final d = r['date']?.toString() ?? '';
              return d.compareTo(startOfMonthStr) >= 0;
            }).toList();

            final effectiveLogs = monthLogs.isNotEmpty ? monthLogs : habitLogs;
            final completedCount =
                effectiveLogs.where((r) => r['is_completed'] == true).length;
            disciplineRate = (completedCount / effectiveLogs.length * 100);

            // Tính số bài tập hoàn thành trong tuần và trong tháng
            for (final log in habitLogs) {
              if (log['is_completed'] == true) {
                final d = DateTime.tryParse(log['date']?.toString() ?? '');
                if (d != null) {
                  if (d.isAfter(
                      startOfWeek.subtract(const Duration(seconds: 1)))) {
                    completedHabitsWeek++;
                  }
                  if (d.isAfter(
                      startOfMonth.subtract(const Duration(seconds: 1)))) {
                    completedHabitsMonth++;
                  }
                }
              }
            }
          }

          // Tính chuỗi ngày liên tục Streak 🔥 từ HabitService
          currentStreak =
              await HabitService(client: client).calculateStreak(userId);
        } catch (e) {
          debugPrint('Lỗi tải habit logs: $e');
        }

        // Mỗi thói quen bóng đá hoàn thành tương đương ~15 phút rèn luyện thể lực
        final totalTrainingWeek = drillMinutesWeek + (completedHabitsWeek * 15);
        final totalTrainingMonth =
            drillMinutesMonth + (completedHabitsMonth * 15);

        // Trả về báo cáo số liệu thực tế của người dùng
        if (hasHabitLogs || matches > 0 || totalDrillSessions > 0) {
          return OverallSummaryReport(
            totalTrainingMinutesWeek: totalTrainingWeek,
            totalTrainingMinutesMonth: totalTrainingMonth,
            totalMatches: matches,
            totalGoals: goals,
            totalAssists: assists,
            averageRating: double.parse(avgRating.toStringAsFixed(1)),
            currentStreakDays: currentStreak,
            disciplineRateMonth:
                double.parse(disciplineRate.toStringAsFixed(1)),
          );
        }
      }
    } catch (e) {
      debugPrint('Lỗi tải dữ liệu thống kê Supabase: $e');
    }

    // Dữ liệu ban đầu sạch khi chưa có hoạt động
    return const OverallSummaryReport(
      totalTrainingMinutesWeek: 0,
      totalTrainingMinutesMonth: 0,
      totalMatches: 0,
      totalGoals: 0,
      totalAssists: 0,
      averageRating: 5.0,
      currentStreakDays: 0,
      disciplineRateMonth: 0.0,
    );
  }

  /// 2. Lấy dữ liệu Biểu đồ cột thể lực 7 ngày gần nhất (Thứ 2 -> Chủ nhật)
  Future<List<WeeklyFitnessStat>> get7DayFitnessStats(String userId) async {
    final now = DateTime.now();
    final List<WeeklyFitnessStat> stats = [];
    final dayNames = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    final client = _client;
    final Map<String, int> drillMinutesByDate = {};
    final Map<String, int> drillCountByDate = {};
    final Map<String, int> completedHabitsByDate = {};

    if (client != null && userId.isNotEmpty) {
      try {
        final sevenDaysAgo = now.subtract(const Duration(days: 6));
        final sevenDaysAgoDate =
            DateTime(sevenDaysAgo.year, sevenDaysAgo.month, sevenDaysAgo.day);
        final sevenDaysAgoStr = _formatDate(sevenDaysAgoDate);

        // 1. Tải các phiên tập drill trong 7 ngày qua (Phân hệ 3)
        final drillSessions = await client
            .from('training_drills_sessions')
            .select('duration_minutes, created_at')
            .eq('user_id', userId)
            .gte('created_at', sevenDaysAgoDate.toIso8601String());

        for (final row in drillSessions) {
          final minutes = (row['duration_minutes'] as num?)?.toInt() ?? 0;
          final dt = DateTime.tryParse(row['created_at']?.toString() ?? '');
          if (dt != null) {
            final dateKey = _formatDate(dt);
            drillMinutesByDate[dateKey] =
                (drillMinutesByDate[dateKey] ?? 0) + minutes;
            drillCountByDate[dateKey] = (drillCountByDate[dateKey] ?? 0) + 1;
          }
        }

        // 2. Tải các bài tập kỷ luật hoàn thành trong 7 ngày qua (Phân hệ 2)
        final habitLogs = await client
            .from('habit_logs')
            .select('date, is_completed')
            .eq('user_id', userId)
            .gte('date', sevenDaysAgoStr)
            .eq('is_completed', true);

        for (final row in habitLogs) {
          final dateKey = row['date']?.toString() ?? '';
          if (dateKey.isNotEmpty) {
            completedHabitsByDate[dateKey] =
                (completedHabitsByDate[dateKey] ?? 0) + 1;
          }
        }
      } catch (e) {
        debugPrint('Lỗi tải 7-day fitness stats từ Supabase: $e');
      }
    }

    // Xây dựng số liệu 7 ngày kết thúc vào ngày hôm nay
    for (int i = 6; i >= 0; i--) {
      final date =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dateKey = _formatDate(date);
      final dayIndex = (date.weekday - 1) % 7;
      final name = dayNames[dayIndex];

      final drillMinutes = drillMinutesByDate[dateKey] ?? 0;
      final drillCount = drillCountByDate[dateKey] ?? 0;
      final habitsCount = completedHabitsByDate[dateKey] ?? 0;

      // Mỗi thói quen kỷ luật hoàn thành tính 15 phút tập luyện
      final totalMinutes = drillMinutes + (habitsCount * 15);
      final totalDrills = drillCount + habitsCount;

      stats.add(WeeklyFitnessStat(
        dayName: name,
        date: date,
        durationMinutes: totalMinutes,
        drillsCount: totalDrills,
      ));
    }

    return stats;
  }

  /// 3. Lấy dữ liệu Lưới lịch nhiệt Heatmap cả tháng (Lịch kỷ luật sân cỏ)
  Future<List<HeatmapDayData>> getMonthlyHeatmap(String userId,
      {int? month, int? year}) async {
    final now = DateTime.now();
    final targetMonth = month ?? now.month;
    final targetYear = year ?? now.year;

    // Số ngày trong tháng
    final daysInMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final List<HeatmapDayData> heatmap = [];

    final client = _client;
    final Map<String, int> completedByDate = {};
    bool hasAnyLogs = false;

    if (client != null && userId.isNotEmpty) {
      try {
        final startDate =
            '$targetYear-${targetMonth.toString().padLeft(2, '0')}-01';
        final endDate =
            '$targetYear-${targetMonth.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';

        // Tải nhật ký kỷ luật thực tế từ habit_logs (Phân hệ 2)
        final logs = await client
            .from('habit_logs')
            .select('date, is_completed')
            .eq('user_id', userId)
            .gte('date', startDate)
            .lte('date', endDate);

        if (logs.isNotEmpty) {
          hasAnyLogs = true;
          for (final item in logs) {
            if (item['is_completed'] == true) {
              final dStr = item['date']?.toString() ?? '';
              if (dStr.isNotEmpty) {
                completedByDate[dStr] = (completedByDate[dStr] ?? 0) + 1;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Lỗi tải monthly heatmap từ Supabase: $e');
      }
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(targetYear, targetMonth, day);
      final dateKey =
          '$targetYear-${targetMonth.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
      int intensity = 0;
      int completed = 0;
      const total = 9; // Tổng số bài tập mẫu mỗi ngày

      if (hasAnyLogs) {
        // Dùng số liệu thực tế đã lưu trên Supabase
        completed = completedByDate[dateKey] ?? 0;
        if (completed >= 6) {
          intensity = 4;
        } else if (completed >= 4) {
          intensity = 3;
        } else if (completed >= 2) {
          intensity = 2;
        } else if (completed >= 1) {
          intensity = 1;
        }
      } else if (date.isBefore(now.add(const Duration(days: 1)))) {
        // Nếu là tài khoản hoàn toàn mới chưa điểm danh ngày nào, hiển thị mức rèn luyện khởi động
        intensity = day == now.day ? 1 : 0;
        completed = day == now.day ? 1 : 0;
      }

      heatmap.add(HeatmapDayData(
        date: date,
        intensityLevel: intensity,
        completedCount: completed,
        totalCount: total,
      ));
    }

    return heatmap;
  }
}
