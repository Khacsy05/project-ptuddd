import 'dart:convert';
import 'tactical_marker.dart';

/// Mô hình bảng chiến thuật & sơ đồ đội hình (bảng `tactical_boards`).
class TacticalBoard {
  final int? id;
  final String userId;
  final String title;
  final String matchFormat;
  final String formation;
  final String playerRole;
  final List<TacticalMarker> markers;
  final String notes;
  final DateTime? updatedAt;

  const TacticalBoard({
    this.id,
    required this.userId,
    required this.title,
    this.matchFormat = '7v7',
    this.formation = '2-3-1',
    this.playerRole = 'Tiền đạo',
    this.markers = const [],
    this.notes = '',
    this.updatedAt,
  });

  factory TacticalBoard.fromJson(Map<String, dynamic> json) {
    return TacticalBoard(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      matchFormat: json['match_format']?.toString() ?? '7v7',
      formation: json['formation']?.toString() ?? '2-3-1',
      playerRole: json['player_role']?.toString() ?? 'Tiền đạo',
      markers: _parseMarkers(json['markers']),
      notes: json['notes']?.toString() ?? '',
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  static List<TacticalMarker> _parseMarkers(dynamic raw) {
    if (raw == null) return const [];
    dynamic decoded = raw;
    if (raw is String) {
      if (raw.trim().isEmpty) return const [];
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        return const [];
      }
    }
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((m) => TacticalMarker.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'title': title,
      'match_format': matchFormat,
      'formation': formation,
      'player_role': playerRole,
      'markers': markers.map((m) => m.toJson()).toList(),
      'notes': notes,
      'updated_at': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  TacticalBoard copyWith({
    int? id,
    String? userId,
    String? title,
    String? matchFormat,
    String? formation,
    String? playerRole,
    List<TacticalMarker>? markers,
    String? notes,
    DateTime? updatedAt,
  }) {
    return TacticalBoard(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      matchFormat: matchFormat ?? this.matchFormat,
      formation: formation ?? this.formation,
      playerRole: playerRole ?? this.playerRole,
      markers: markers ?? this.markers,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static List<TacticalBoard> filterBoards(
    List<TacticalBoard> items, {
    String format = 'Tất cả',
    String query = '',
  }) {
    final normalizedQuery = _normalizeVietnamese(query);
    return items.where((board) {
      final matchesFormat = format == 'Tất cả' || board.matchFormat == format;
      if (!matchesFormat) return false;
      if (normalizedQuery.isEmpty) return true;
      final haystack =
          _normalizeVietnamese('${board.title} ${board.formation} ${board.notes}');
      return haystack.contains(normalizedQuery);
    }).toList();
  }

  static String _normalizeVietnamese(String input) {
    const withAccents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    final lower = input.toLowerCase().trim();
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      final idx = withAccents.indexOf(ch);
      buffer.write(idx != -1 ? withoutAccents[idx] : ch);
    }
    return buffer.toString();
  }
}
