/// Đại diện cho một vị trí cầu thủ trên bảng chiến thuật 2D.
class TacticalMarker {
  static const double minCoord = 0.06;
  static const double maxCoord = 0.94;

  final String id;
  final String label;
  final double x;
  final double y;
  final bool isMe;
  final bool isOpponent;

  const TacticalMarker({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    this.isMe = false,
    this.isOpponent = false,
  });

  /// Kẹp tọa độ vào [0.06, 0.94] để marker luôn nằm gọn trong mặt sân.
  TacticalMarker clamped() {
    return copyWith(
      x: x.clamp(minCoord, maxCoord).toDouble(),
      y: y.clamp(minCoord, maxCoord).toDouble(),
    );
  }

  factory TacticalMarker.fromJson(Map<String, dynamic> json) {
    return TacticalMarker(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      isMe: json['is_me'] == true,
      isOpponent: json['is_opponent'] == true,
    ).clamped();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'x': x,
      'y': y,
      'is_me': isMe,
      'is_opponent': isOpponent,
    };
  }

  TacticalMarker copyWith({
    String? id,
    String? label,
    double? x,
    double? y,
    bool? isMe,
    bool? isOpponent,
  }) {
    return TacticalMarker(
      id: id ?? this.id,
      label: label ?? this.label,
      x: x ?? this.x,
      y: y ?? this.y,
      isMe: isMe ?? this.isMe,
      isOpponent: isOpponent ?? this.isOpponent,
    );
  }
}
