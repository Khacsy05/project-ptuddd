import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import '../models/habit_model.dart';

/// Dịch vụ quản lý thói quen kỷ luật bài tập & lịch sử check-in
/// Phân hệ 2: Kỷ luật thói quen & Dashboard (Supabase Backend Sync)
class HabitService {
  final SupabaseClient? _client;

  HabitService({SupabaseClient? client})
      : _client = client ?? (Supabase.instance.isInitialized ? supabase : null);

  static final List<HabitModel> defaultSeedHabits = [
    // 1. Kỹ thuật bóng đá
    HabitModel(
      id: '1',
      title: 'Tâng bóng cảm giác 2 chân',
      description: 'Duy trì sự nhạy bén và cảm giác chạm mu bàn chân',
      category: HabitCategory.technical,
      type: HabitType.quantitative,
      targetValue: 500,
      currentValue: 0,
      unit: 'cái',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '2',
      title: 'Chuyền bóng bật tường 1 chạm',
      description: 'Luyện phản xạ cổ chân và đỡ bóng dính bước 1',
      category: HabitCategory.technical,
      type: HabitType.qualitative,
      targetValue: 1,
      currentValue: 0,
      unit: 'phiên',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '3',
      title: 'Sút phạt góc hẹp & cứa lòng',
      description: '10 cú góc chữ A chân thuận & 10 cú chân không thuận',
      category: HabitCategory.technical,
      type: HabitType.quantitative,
      targetValue: 20,
      currentValue: 0,
      unit: 'quả',
      isCompletedToday: false,
    ),

    // 2. Thể lực
    HabitModel(
      id: '4',
      title: 'Chạy biến tốc (Interval Sprint)',
      description: 'Bứt tốc 100m nghỉ 30s x 10 hiệp tăng VO2 max',
      category: HabitCategory.fitness,
      type: HabitType.quantitative,
      targetValue: 5.0,
      currentValue: 0,
      unit: 'km',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '5',
      title: 'Plank & Cơ bụng cốt lõi (Core)',
      description: 'Cải thiện thăng bằng và sức mạnh tranh chấp tì đè',
      category: HabitCategory.fitness,
      type: HabitType.quantitative,
      targetValue: 15,
      currentValue: 0,
      unit: 'phút',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '6',
      title: 'Giãn cơ Foam Roller sau tập',
      description: 'Thả lỏng cơ đùi trước, bắp chuối và gân kheo tránh chấn thương',
      category: HabitCategory.fitness,
      type: HabitType.qualitative,
      targetValue: 1,
      currentValue: 0,
      unit: 'lần',
      isCompletedToday: false,
    ),

    // 3. Dinh dưỡng
    HabitModel(
      id: '7',
      title: 'Uống đủ nước & Bù điện giải',
      description: 'Duy trì nước cho các sợi cơ, chống mỏi cơ và chuột rút',
      category: HabitCategory.nutrition,
      type: HabitType.quantitative,
      targetValue: 3.0,
      currentValue: 0,
      unit: 'lít',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '8',
      title: 'Bổ sung Protein phục hồi cơ',
      description: 'Nạp protein sạch và carb hấp thu chậm sau khi tập luyện',
      category: HabitCategory.nutrition,
      type: HabitType.qualitative,
      targetValue: 1,
      currentValue: 0,
      unit: 'bữa',
      isCompletedToday: false,
    ),
    HabitModel(
      id: '9',
      title: 'Ngủ đủ 8 tiếng phục hồi thể lực',
      description: 'Đi ngủ trước 23h để cơ bắp tái tạo tối đa',
      category: HabitCategory.nutrition,
      type: HabitType.qualitative,
      targetValue: 1,
      currentValue: 0,
      unit: 'đêm',
      isCompletedToday: false,
    ),
  ];

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 1. Tải danh sách thói quen và trạng thái check-in theo Ngày
  Future<List<HabitModel>> getHabitsForDate(String userId, DateTime date) async {
    final client = _client;
    if (client == null || userId.isEmpty) {
      return defaultSeedHabits;
    }

    try {
      final dateStr = _formatDate(date);

      // 1. Tải các bài tập của user từ bảng football_habits
      final habitsData = await client
          .from('football_habits')
          .select()
          .eq('user_id', userId)
          .order('id', ascending: true);

      List<Map<String, dynamic>> rows = List<Map<String, dynamic>>.from(habitsData);

      // Nếu tài khoản mới chưa có thói quen nào, tự động seed bộ 9 thói quen mẫu lên Cloud
      if (rows.isEmpty) {
        for (final sample in defaultSeedHabits) {
          try {
            final inserted = await client.from('football_habits').insert({
              'user_id': userId,
              'title': sample.title,
              'category': HabitModel.categoryToString(sample.category),
              'target_value': sample.targetValue.round(),
              'unit': sample.unit,
              'color_value': sample.colorValue.toSigned(32),
              'icon_name': sample.iconName,
            }).select().maybeSingle();

            if (inserted != null) {
              rows.add(Map<String, dynamic>.from(inserted));
            }
          } catch (seedErr) {
            debugPrint('Lỗi seed habit: $seedErr');
          }
        }
      }

      if (rows.isEmpty) {
        return defaultSeedHabits;
      }

      // 2. Tải lịch sử check-in ngày đó từ bảng habit_logs
      final logsData = await client
          .from('habit_logs')
          .select()
          .eq('user_id', userId)
          .eq('date', dateStr);

      final Map<String, Map<String, dynamic>> logsMap = {};
      for (final log in logsData) {
        final habitId = log['habit_id']?.toString() ?? '';
        if (habitId.isNotEmpty) {
          logsMap[habitId] = Map<String, dynamic>.from(log);
        }
      }

      // 3. Khởi tạo danh sách HabitModel kết hợp dữ liệu log
      return rows.map((row) {
        final habitId = row['id']?.toString() ?? '';
        final log = logsMap[habitId];
        return HabitModel.fromJson(row, log);
      }).toList();
    } catch (e) {
      debugPrint('Lỗi tải thói quen từ Supabase ($e). Dùng fallback.');
      return defaultSeedHabits;
    }
  }

  /// 2. Thêm mới bài tập thói quen vào football_habits
  Future<HabitModel?> createHabit(String userId, HabitModel habit) async {
    final client = _client;
    if (client == null || userId.isEmpty) return habit;

    try {
      final inserted = await client.from('football_habits').insert({
        'user_id': userId,
        'title': habit.title,
        'category': HabitModel.categoryToString(habit.category),
        'target_value': habit.targetValue.round(),
        'unit': habit.unit,
        'color_value': habit.colorValue.toSigned(32),
        'icon_name': habit.iconName,
      }).select().maybeSingle();

      if (inserted != null) {
        return HabitModel.fromJson(inserted);
      }
    } catch (e) {
      debugPrint('Lỗi tạo bài tập thói quen: $e');
    }
    return habit;
  }

  /// 3. Cập nhật bài tập thói quen trong football_habits
  Future<void> updateHabit(HabitModel habit) async {
    final client = _client;
    final intId = int.tryParse(habit.id);
    if (client == null || intId == null) return;

    try {
      await client.from('football_habits').update({
        'title': habit.title,
        'category': HabitModel.categoryToString(habit.category),
        'target_value': habit.targetValue.round(),
        'unit': habit.unit,
      }).eq('id', intId);
    } catch (e) {
      debugPrint('Lỗi cập nhật bài tập: $e');
    }
  }

  /// 4. Xóa bài tập thói quen khỏi football_habits
  Future<void> deleteHabit(String habitId) async {
    final client = _client;
    final intId = int.tryParse(habitId);
    if (client == null || intId == null) return;

    try {
      await client.from('football_habits').delete().eq('id', intId);
    } catch (e) {
      debugPrint('Lỗi xóa bài tập: $e');
    }
  }

  /// 5. Ghi nhận check-in hoặc cập nhật giá trị thực tế vào habit_logs
  Future<void> logProgress({
    required String userId,
    required String habitId,
    required DateTime date,
    required double actualValue,
    required bool isCompleted,
  }) async {
    final client = _client;
    final intId = int.tryParse(habitId);
    if (client == null || userId.isEmpty || intId == null) return;

    try {
      final dateStr = _formatDate(date);

      await client.from('habit_logs').upsert({
        'habit_id': intId,
        'user_id': userId,
        'date': dateStr,
        'actual_value': actualValue.round(),
        'is_completed': isCompleted,
      }, onConflict: 'habit_id,date');
    } catch (e) {
      debugPrint('Lỗi ghi log kỷ luật habit_logs: $e');
    }
  }

  /// 6. Tính chuỗi ngày rèn luyện liên tục (Streak) từ habit_logs
  Future<int> calculateStreak(String userId) async {
    final client = _client;
    if (client == null || userId.isEmpty) return 7;

    try {
      final logs = await client
          .from('habit_logs')
          .select('date')
          .eq('user_id', userId)
          .eq('is_completed', true);

      final Set<String> completedDates = {};
      for (final item in logs) {
        final d = item['date']?.toString();
        if (d != null && d.isNotEmpty) {
          completedDates.add(d);
        }
      }

      if (completedDates.isEmpty) return 0;

      final now = DateTime.now();
      int streak = 0;
      DateTime checkDate = DateTime(now.year, now.month, now.day);

      // Nếu hôm nay chưa hoàn thành bài nào, kiểm tra từ hôm qua
      if (!completedDates.contains(_formatDate(checkDate))) {
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      while (completedDates.contains(_formatDate(checkDate))) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      return streak;
    } catch (e) {
      debugPrint('Lỗi tính streak: $e');
      return 7;
    }
  }

  /// 7. Lấy danh sách các ngày đã hoàn thành bài tập trong tuần hiện tại (dành cho Weekly Calendar Strip)
  Future<Set<String>> getCompletedDatesInWeek(String userId, DateTime startOfWeek, DateTime endOfWeek) async {
    final client = _client;
    if (client == null || userId.isEmpty) {
      return {};
    }

    try {
      final startStr = _formatDate(startOfWeek);
      final endStr = _formatDate(endOfWeek);

      final logs = await client
          .from('habit_logs')
          .select('date')
          .eq('user_id', userId)
          .eq('is_completed', true)
          .gte('date', startStr)
          .lte('date', endStr);

      final Set<String> result = {};
      for (final row in logs) {
        final d = row['date']?.toString();
        if (d != null) {
          result.add(d);
        }
      }
      return result;
    } catch (e) {
      debugPrint('Lỗi lấy ngày hoàn thành trong tuần: $e');
      return {};
    }
  }
}
