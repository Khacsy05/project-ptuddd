import 'tactical_marker.dart';

class _SlotSpec {
  final String label;
  final double x;
  final double y;
  final bool defaultMe;

  const _SlotSpec(this.label, this.x, this.y, {this.defaultMe = false});
}

/// Thư viện sơ đồ đội hình mẫu cho sân 5, sân 7 và sân 11.
class TacticalPresets {
  static const List<String> formats = ['5v5', '7v7', '11v11'];
  static const List<String> playerRoles = [
    'Thủ môn',
    'Hậu vệ',
    'Tiền vệ',
    'Tiền đạo',
  ];

  static const Map<String, Map<String, List<_SlotSpec>>> _templates = {
    '5v5': {
      '1-2-1': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('FIX', 0.50, 0.68),
        _SlotSpec('ALA-L', 0.22, 0.45),
        _SlotSpec('ALA-R', 0.78, 0.45),
        _SlotSpec('PIV', 0.50, 0.20, defaultMe: true),
      ],
      '2-2': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('DEF-L', 0.30, 0.65),
        _SlotSpec('DEF-R', 0.70, 0.65),
        _SlotSpec('ATT-L', 0.30, 0.25),
        _SlotSpec('ATT-R', 0.70, 0.25, defaultMe: true),
      ],
      '1-1-2': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('FIX', 0.50, 0.70),
        _SlotSpec('CM', 0.50, 0.48),
        _SlotSpec('ST-L', 0.30, 0.22),
        _SlotSpec('ST-R', 0.70, 0.22, defaultMe: true),
      ],
    },
    '7v7': {
      '2-3-1': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('CB-L', 0.32, 0.68),
        _SlotSpec('CB-R', 0.68, 0.68),
        _SlotSpec('LM', 0.18, 0.45),
        _SlotSpec('CM', 0.50, 0.47),
        _SlotSpec('RM', 0.82, 0.45),
        _SlotSpec('ST', 0.50, 0.18, defaultMe: true),
      ],
      '3-2-1': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('LB', 0.20, 0.66),
        _SlotSpec('CB', 0.50, 0.70),
        _SlotSpec('RB', 0.80, 0.66),
        _SlotSpec('CM-L', 0.35, 0.44),
        _SlotSpec('CM-R', 0.65, 0.44),
        _SlotSpec('ST', 0.50, 0.18, defaultMe: true),
      ],
      '2-2-2': [
        _SlotSpec('GK', 0.50, 0.88),
        _SlotSpec('CB-L', 0.32, 0.68),
        _SlotSpec('CB-R', 0.68, 0.68),
        _SlotSpec('CM-L', 0.32, 0.45),
        _SlotSpec('CM-R', 0.68, 0.45),
        _SlotSpec('ST-L', 0.34, 0.20),
        _SlotSpec('ST-R', 0.66, 0.20, defaultMe: true),
      ],
    },
    '11v11': {
      '4-3-3': [
        _SlotSpec('GK', 0.50, 0.90),
        _SlotSpec('LB', 0.16, 0.68),
        _SlotSpec('LCB', 0.38, 0.72),
        _SlotSpec('RCB', 0.62, 0.72),
        _SlotSpec('RB', 0.84, 0.68),
        _SlotSpec('LCM', 0.28, 0.47),
        _SlotSpec('CDM', 0.50, 0.52),
        _SlotSpec('RCM', 0.72, 0.47),
        _SlotSpec('LW', 0.20, 0.22),
        _SlotSpec('ST', 0.50, 0.16, defaultMe: true),
        _SlotSpec('RW', 0.80, 0.22),
      ],
      '4-4-2': [
        _SlotSpec('GK', 0.50, 0.90),
        _SlotSpec('LB', 0.16, 0.68),
        _SlotSpec('LCB', 0.38, 0.72),
        _SlotSpec('RCB', 0.62, 0.72),
        _SlotSpec('RB', 0.84, 0.68),
        _SlotSpec('LM', 0.16, 0.45),
        _SlotSpec('LCM', 0.39, 0.48),
        _SlotSpec('RCM', 0.61, 0.48),
        _SlotSpec('RM', 0.84, 0.45),
        _SlotSpec('ST-L', 0.36, 0.20),
        _SlotSpec('ST-R', 0.64, 0.20, defaultMe: true),
      ],
      '3-5-2': [
        _SlotSpec('GK', 0.50, 0.90),
        _SlotSpec('LCB', 0.26, 0.72),
        _SlotSpec('CB', 0.50, 0.74),
        _SlotSpec('RCB', 0.74, 0.72),
        _SlotSpec('LWB', 0.14, 0.48),
        _SlotSpec('LCM', 0.36, 0.50),
        _SlotSpec('CAM', 0.50, 0.38),
        _SlotSpec('RCM', 0.64, 0.50),
        _SlotSpec('RWB', 0.86, 0.48),
        _SlotSpec('ST-L', 0.36, 0.18),
        _SlotSpec('ST-R', 0.64, 0.18, defaultMe: true),
      ],
    },
  };

  static List<String> formationsFor(String format) {
    final map = _templates[format] ?? _templates['7v7']!;
    return map.keys.toList();
  }

  static List<TacticalMarker> buildFormationMarkers(
    String format,
    String formation, {
    String myRoleLabel = 'Tôi',
  }) {
    final formatTemplates = _templates[format] ?? _templates['7v7']!;
    final slots =
        formatTemplates[formation] ?? formatTemplates.values.first;
    final hasDefaultMe = slots.any((s) => s.defaultMe);

    return List.generate(slots.length, (index) {
      final slot = slots[index];
      final isMe = slot.defaultMe || (!hasDefaultMe && index == slots.length - 1);
      return TacticalMarker(
        id: 'p_${index + 1}',
        label: slot.label.isNotEmpty ? slot.label : myRoleLabel,
        x: slot.x,
        y: slot.y,
        isMe: isMe,
      ).clamped();
    });
  }

  /// Đặt lại tối đa 1 marker đồng đội làm vị trí của tôi; bỏ qua marker đối thủ.
  static List<TacticalMarker> selectMyMarker(
    List<TacticalMarker> markers,
    String markerId,
  ) {
    final targetIndex =
        markers.indexWhere((m) => m.id == markerId && !m.isOpponent);
    if (targetIndex == -1) return List<TacticalMarker>.from(markers);

    return markers
        .map((m) => m.copyWith(isMe: !m.isOpponent && m.id == markerId))
        .toList();
  }
}
