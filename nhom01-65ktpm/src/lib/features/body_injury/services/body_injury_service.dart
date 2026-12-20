import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../main.dart';
import '../models/body_metric_log.dart';
import '../models/injury_log.dart';

/// Tóm tắt chỉ số thể trạng mới nhất và số chấn thương đang theo dõi.
class BodyInjurySummary {
  final BodyMetricLog? latestMetric;
  final int activeInjuryCount;

  const BodyInjurySummary({
    this.latestMetric,
    this.activeInjuryCount = 0,
  });
}

/// CRUD Supabase cho bảng `body_metric_logs` và `injury_logs`.
class BodyInjuryService {
  final SupabaseClient? _client;

  /// Không ném lỗi khi `Supabase.instance` chưa khởi tạo để hỗ trợ test.
  BodyInjuryService({SupabaseClient? client})
      : _client = client ?? _tryDefaultClient();

  static SupabaseClient? _tryDefaultClient() {
    try {
      return Supabase.instance.isInitialized ? supabase : null;
    } catch (_) {
      return null;
    }
  }

  SupabaseClient _requireClient([String? userId]) {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase chưa được khởi tạo.');
    }
    if (userId != null && userId.trim().isEmpty) {
      throw StateError('Chưa xác định được người dùng hiện tại.');
    }
    return client;
  }

  Future<List<BodyMetricLog>> listMetrics(String userId) async {
    final client = _requireClient(userId);
    final rows = await client
        .from('body_metric_logs')
        .select()
        .eq('user_id', userId)
        .order('recorded_date', ascending: false)
        .order('id', ascending: false);
    return (rows as List)
        .map((row) => BodyMetricLog.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<BodyMetricLog> saveMetric(BodyMetricLog log) async {
    final client = _requireClient(log.userId);
    if (log.id == null) {
      final row = await client
          .from('body_metric_logs')
          .insert(log.toJson())
          .select()
          .single();
      return BodyMetricLog.fromJson(row);
    }
    final row = await client
        .from('body_metric_logs')
        .update(log.toJson())
        .eq('id', log.id!)
        .select()
        .single();
    return BodyMetricLog.fromJson(row);
  }

  Future<void> deleteMetric(int id) async {
    final client = _requireClient();
    await client.from('body_metric_logs').delete().eq('id', id);
  }

  Future<List<InjuryLog>> listInjuries(String userId) async {
    final client = _requireClient(userId);
    final rows = await client
        .from('injury_logs')
        .select()
        .eq('user_id', userId)
        .order('injured_date', ascending: false)
        .order('id', ascending: false);
    return (rows as List)
        .map((row) => InjuryLog.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<InjuryLog> saveInjury(InjuryLog injury) async {
    final client = _requireClient(injury.userId);
    if (injury.id == null) {
      final row = await client
          .from('injury_logs')
          .insert(injury.toJson())
          .select()
          .single();
      return InjuryLog.fromJson(row);
    }
    final row = await client
        .from('injury_logs')
        .update(injury.toJson())
        .eq('id', injury.id!)
        .select()
        .single();
    return InjuryLog.fromJson(row);
  }

  Future<InjuryLog> markRecovered(
    InjuryLog injury, {
    DateTime? recoveredDate,
  }) async {
    return saveInjury(
      buildRecoveredCopy(injury, recoveredDate: recoveredDate),
    );
  }

  Future<void> deleteInjury(int id) async {
    final client = _requireClient();
    await client.from('injury_logs').delete().eq('id', id);
  }

  static InjuryLog buildRecoveredCopy(
    InjuryLog injury, {
    DateTime? recoveredDate,
  }) {
    return injury.copyWith(
      status: 'Đã hồi phục',
      recoveredDate: recoveredDate ?? DateTime.now(),
    );
  }

  static BodyInjurySummary summarize(
    List<BodyMetricLog> metrics,
    List<InjuryLog> injuries,
  ) {
    BodyMetricLog? latest;
    for (final metric in metrics) {
      if (latest == null) {
        latest = metric;
        continue;
      }
      final dateCmp = metric.recordedDate.compareTo(latest.recordedDate);
      if (dateCmp > 0 ||
          (dateCmp == 0 && (metric.id ?? 0) > (latest.id ?? 0))) {
        latest = metric;
      }
    }
    final activeCount = injuries.where((item) => item.isActive).length;
    return BodyInjurySummary(
      latestMetric: latest,
      activeInjuryCount: activeCount,
    );
  }
}
