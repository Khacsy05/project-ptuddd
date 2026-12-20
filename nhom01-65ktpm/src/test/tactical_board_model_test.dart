import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_board.dart';
import 'package:src/features/tactical_board/models/tactical_marker.dart';
import 'package:src/features/tactical_board/models/tactical_presets.dart';

void main() {
  test('TacticalMarker.clamped kẹp tọa độ trong [0.06, 0.94]', () {
    const out = TacticalMarker(
      id: 'm1',
      label: 'ST',
      x: -0.5,
      y: 1.4,
      isMe: true,
    );
    final clamped = out.clamped();
    expect(clamped.x, 0.06);
    expect(clamped.y, 0.94);
    expect(clamped.isMe, isTrue);
  });

  test('TacticalPresets sinh đúng quân số cho 5v5, 7v7, 11v11 và đổi isMe duy nhất',
      () {
    expect(TacticalPresets.buildFormationMarkers('5v5', '1-2-1').length, 5);
    expect(TacticalPresets.buildFormationMarkers('7v7', '2-3-1').length, 7);
    expect(TacticalPresets.buildFormationMarkers('11v11', '4-3-3').length, 11);
    expect(TacticalPresets.buildFormationMarkers('7v7', 'unknown').length, 7);

    final base = [
      const TacticalMarker(id: '1', label: 'GK', x: 0.5, y: 0.9),
      const TacticalMarker(id: '2', label: 'ST', x: 0.5, y: 0.2, isMe: true),
      const TacticalMarker(
        id: 'opp',
        label: 'Địch',
        x: 0.5,
        y: 0.4,
        isOpponent: true,
      ),
    ];
    final selected = TacticalPresets.selectMyMarker(base, '1');
    expect(selected.where((m) => m.isMe).map((m) => m.id).toList(), ['1']);

    final ignoreOpp = TacticalPresets.selectMyMarker(selected, 'opp');
    expect(ignoreOpp.where((m) => m.isMe).map((m) => m.id).toList(), ['1']);
  });

  test('TacticalBoard parse markers từ List hoặc JSON string và lọc theo format/query',
      () {
    final board = TacticalBoard(
      userId: 'u1',
      title: 'Đội hình ép sân cánh trái',
      matchFormat: '7v7',
      formation: '2-3-1',
      playerRole: 'Tiền đạo',
      markers: TacticalPresets.buildFormationMarkers('7v7', '2-3-1'),
      notes: 'Chồng biên nhanh',
    );
    final json = board.toJson();
    expect(json.containsKey('id'), isFalse);

    final fromString = TacticalBoard.fromJson({
      ...json,
      'id': 12,
      'markers': jsonEncode(json['markers']),
    });
    expect(fromString.id, 12);
    expect(fromString.markers.length, 7);

    final fromNull = TacticalBoard.fromJson({
      ...json,
      'id': 13,
      'markers': null,
    });
    expect(fromNull.markers, isEmpty);

    final filtered = TacticalBoard.filterBoards(
      [fromString],
      format: '7v7',
      query: 'ep san',
    );
    expect(filtered.length, 1);
  });
}
