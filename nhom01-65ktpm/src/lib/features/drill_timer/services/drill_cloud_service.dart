import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../main.dart';
import '../models/drill_session.dart';

class DrillCloudService {
  final SupabaseClient _client;

  DrillCloudService({SupabaseClient? client}) : _client = client ?? supabase;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<DrillSession> saveSession({
    required String drillName,
    required int durationMinutes,
    required int setsCompleted,
  }) async {
    final userId = currentUserId;
    if (userId == null || userId.isEmpty) {
      throw Exception('Người dùng chưa đăng nhập để lưu phiên tập.');
    }

    final payload = {
      'user_id': userId,
      'drill_name': drillName,
      'duration_minutes': durationMinutes > 0 ? durationMinutes : 1,
      'sets_completed': setsCompleted > 0 ? setsCompleted : 1,
    };

    final row = await _client
        .from('training_drills_sessions')
        .insert(payload)
        .select()
        .single();

    return DrillSession.fromSupabaseMap(row);
  }

  Future<List<DrillSession>> fetchSessions() async {
    final userId = currentUserId;
    if (userId == null || userId.isEmpty) {
      return [];
    }

    final rows = await _client
        .from('training_drills_sessions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => DrillSession.fromSupabaseMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteSession(int sessionId) async {
    await _client
        .from('training_drills_sessions')
        .delete()
        .eq('id', sessionId);
  }

  Future<int> getTotalMinutesTrained() async {
    final sessions = await fetchSessions();
    return sessions.fold<int>(0, (sum, item) => sum + item.durationMinutes);
  }
}
