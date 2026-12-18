import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import '../models/match_journal.dart';

/// CRUD bảng `match_journals`. Ảnh lưu URL vào cột `image_url` có sẵn.
///
/// Tương thích ngược: nếu CSDL chưa chạy migration v2 (chưa có cột đối thủ,
/// tỉ số, thẻ...), nhật ký vẫn được lưu với các cột cũ và [v2Missing] = true
/// để giao diện báo cho người dùng. Không bao giờ chặn việc lưu nhật ký.
class MatchJournalService {
  final SupabaseClient _client;

  MatchJournalService({SupabaseClient? client}) : _client = client ?? supabase;

  /// Trạng thái CSDL trong phiên chạy app (dùng chung mọi màn hình):
  /// true = chưa có cột v2, false = đã có, null = chưa biết.
  static bool? v2Missing;

  /// Lần lưu gần nhất có phải bỏ bớt cột v2 không.
  bool lastSaveWasLegacy = false;

  Future<List<MatchJournal>> listMine(String userId) async {
    final rows = await _client
        .from('match_journals')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);
    final list = (rows as List).cast<Map<String, dynamic>>();
    final detected = detectV2Missing(list);
    if (detected != null) v2Missing = detected;
    return list.map(MatchJournal.fromJson).toList();
  }

  /// `select()` trả về mọi cột đang có: dòng nào thiếu khóa `opponent`
  /// nghĩa là CSDL chưa nâng cấp. Không có dòng nào thì chưa biết (null).
  static bool? detectV2Missing(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return null;
    return !rows.first.containsKey('opponent');
  }

  /// Bỏ các cột v2 khỏi dữ liệu gửi lên (dùng khi CSDL chưa nâng cấp).
  static Map<String, dynamic> legacyJson(Map<String, dynamic> json) =>
      Map.of(json)..removeWhere((k, _) => MatchJournal.v2Columns.contains(k));

  Future<MatchJournal> save(MatchJournal journal) async {
    lastSaveWasLegacy = false;
    final full = journal.toJson();
    if (v2Missing == true) {
      lastSaveWasLegacy = true;
      return MatchJournal.fromJson(await writeRow(legacyJson(full), journal.id));
    }
    try {
      final row = await writeRow(full, journal.id);
      v2Missing = false;
      return MatchJournal.fromJson(row);
    } on PostgrestException catch (e) {
      if (!isMissingV2Column(e)) rethrow;
      v2Missing = true;
      lastSaveWasLegacy = true;
      return MatchJournal.fromJson(await writeRow(legacyJson(full), journal.id));
    }
  }

  /// Ghi một dòng (insert khi [id] null, ngược lại update). Tách riêng để test.
  Future<Map<String, dynamic>> writeRow(Map<String, dynamic> json, int? id) async {
    if (id == null) {
      return await _client.from('match_journals').insert(json).select().single();
    }
    return await _client
        .from('match_journals')
        .update(json)
        .eq('id', id)
        .select()
        .single();
  }

  /// CSDL chưa chạy migration v2 → PostgREST (PGRST204) hoặc Postgres (42703)
  /// báo không tìm thấy một trong các cột v2.
  static bool isMissingV2Column(PostgrestException e) {
    final msg = e.message.toLowerCase();
    final mentionsV2 = MatchJournal.v2Columns
        .any((c) => msg.contains("'$c'") || msg.contains('"$c"'));
    return mentionsV2 &&
        (e.code == 'PGRST204' || e.code == '42703' || msg.contains('column'));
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
