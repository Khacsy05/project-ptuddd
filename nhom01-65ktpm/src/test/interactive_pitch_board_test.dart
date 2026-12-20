import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_marker.dart';
import 'package:src/features/tactical_board/widgets/interactive_pitch_board.dart';

void main() {
  testWidgets(
      'InteractivePitchBoard chạm marker kích hoạt chọn và kéo cập nhật tọa độ kẹp biên',
      (tester) async {
    String? tappedId;
    TacticalMarker? movedMarker;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 400,
            child: InteractivePitchBoard(
              markers: const [
                TacticalMarker(
                    id: 'm1', label: 'ST', x: 0.5, y: 0.5, isMe: true),
              ],
              onMarkerTap: (m) => tappedId = m.id,
              onMarkerMoved: (m) => movedMarker = m,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ST'));
    await tester.pump();
    expect(tappedId, 'm1');

    await tester.drag(find.text('ST'), const Offset(500, -500));
    await tester.pump();
    expect(movedMarker, isNotNull);
    expect(movedMarker!.x, inInclusiveRange(0.06, 0.94));
    expect(movedMarker!.y, inInclusiveRange(0.06, 0.94));
  });

  testWidgets('InteractivePitchBoard chế độ readOnly bỏ qua tap và drag',
      (tester) async {
    String? tappedId;
    TacticalMarker? movedMarker;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 400,
            child: InteractivePitchBoard(
              readOnly: true,
              markers: const [
                TacticalMarker(id: 'm1', label: 'CM', x: 0.5, y: 0.5),
              ],
              onMarkerTap: (m) => tappedId = m.id,
              onMarkerMoved: (m) => movedMarker = m,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('CM'));
    await tester.drag(find.text('CM'), const Offset(100, 100));
    await tester.pump();

    expect(tappedId, isNull);
    expect(movedMarker, isNull);
  });
}
