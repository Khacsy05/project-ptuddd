import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../main.dart';
import '../models/tactical_board.dart';

/// Dịch vụ CRUD bảng `tactical_boards` trên Supabase.
class TacticalBoardService {
  final SupabaseClient? _client;

  TacticalBoardService({SupabaseClient? client})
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

  Future<List<TacticalBoard>> listMine(String userId) async {
    final client = _requireClient(userId);
    final rows = await client
        .from('tactical_boards')
        .select()
        .eq('user_id', userId)
        .order('updated_at', ascending: false)
        .order('id', ascending: false);
    return (rows as List)
        .map((row) => TacticalBoard.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<TacticalBoard> save(TacticalBoard board) async {
    final client = _requireClient(board.userId);
    final payload = board.copyWith(updatedAt: DateTime.now()).toJson();
    if (board.id == null) {
      final row = await client
          .from('tactical_boards')
          .insert(payload)
          .select()
          .single();
      return TacticalBoard.fromJson(row);
    }
    final row = await client
        .from('tactical_boards')
        .update(payload)
        .eq('id', board.id!)
        .select()
        .single();
    return TacticalBoard.fromJson(row);
  }

  Future<void> delete(int id) async {
    final client = _requireClient();
    await client.from('tactical_boards').delete().eq('id', id);
  }
}
