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
}
