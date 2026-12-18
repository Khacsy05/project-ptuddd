import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import '../models/match_journal.dart';

/// Lỗi khi bảng `match_journals` trên Supabase chưa có các cột mở rộng v2.
class MatchJournalSchemaException implements Exception {
  const MatchJournalSchemaException();

  @override
  String toString() =>
      'CSDL chưa có cột mở rộng (đối thủ, tỉ số, thẻ tình huống). '
      'Hãy chạy file Database/migrations/2026_12_match_journal_v2.sql '
      'trong Supabase SQL Editor.';
}

/// CRUD bảng `match_journals`. Ảnh lưu URL vào cột `image_url` có sẵn.
class MatchJournalService {
  final SupabaseClient _client;

  MatchJournalService({SupabaseClient? client}) : _client = client ?? supabase;

  Future<List<MatchJournal>> listMine(String userId) async {
    final rows = await _client
        .from('match_journals')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);
    return (rows as List)
        .map((row) => MatchJournal.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<MatchJournal> save(MatchJournal journal) async {
    try {
      if (journal.id == null) {
        final row = await _client
            .from('match_journals')
            .insert(journal.toJson())
            .select()
            .single();
        return MatchJournal.fromJson(row);
      }
      final row = await _client
          .from('match_journals')
          .update(journal.toJson())
          .eq('id', journal.id!)
          .select()
          .single();
      return MatchJournal.fromJson(row);
    } on PostgrestException catch (e) {
      if (isMissingV2Column(e)) {
        throw const MatchJournalSchemaException();
      }
      rethrow;
    }
  }

  /// CSDL chưa chạy migration v2 → PostgREST báo không tìm thấy cột.
  static bool isMissingV2Column(PostgrestException e) {
    final msg = e.message.toLowerCase();
    final mentionsV2 = MatchJournal.v2Columns.any((c) => msg.contains("'$c'"));
    return mentionsV2 && (e.code == 'PGRST204' || msg.contains('column'));
  }

  Future<void> delete(int id) async {
    await _client.from('match_journals').delete().eq('id', id);
  }

  /// Upload ảnh sân bóng theo đặc tả BACKEND_AUTH_SPEC.md:
  /// Bucket: 'match_photos' (Public), cấu trúc: `<user_id>/match_<timestamp>.<ext>`
  /// Nếu bucket 'match_photos' chưa được tạo trên Supabase, fallback sang 'avatars'.
  Future<String> uploadPhoto({
    required String userId,
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final ext = fileExtension.replaceAll('.', '').toLowerCase();
    final path = '$userId/match_${DateTime.now().millisecondsSinceEpoch}.$ext';

    try {
      await _client.storage.from('match_photos').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
          );
      return _client.storage.from('match_photos').getPublicUrl(path);
    } catch (_) {
      // Fallback sang bucket 'avatars' đã có sẵn trên CSDL
      await _client.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
          );
      return _client.storage.from('avatars').getPublicUrl(path);
    }
  }
}
