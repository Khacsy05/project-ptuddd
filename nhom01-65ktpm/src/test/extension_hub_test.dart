import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/ai_coach/views/ai_coach_screen.dart';
import 'package:src/features/body_injury/views/body_injury_screen.dart';
import 'package:src/features/extensions/extension_hub_section.dart';
import 'package:src/features/tactical_board/views/tactical_board_list_screen.dart';

void main() {
  testWidgets(
      'ExtensionHubSection hiển thị cả 3 lối tắt và điều hướng đúng màn hình',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ExtensionHubSection()),
        ),
      ),
    );

    expect(find.text('Sổ Tay Thể Trạng & Chấn Thương'), findsOneWidget);
    expect(find.text('Bảng Chiến Thuật 2D'), findsOneWidget);
    expect(find.text('Trợ Lý HLV Ảo (AI Coach)'), findsOneWidget);

    await tester.tap(find.text('Sổ Tay Thể Trạng & Chấn Thương'));
    await tester.pumpAndSettle();
    expect(find.byType(BodyInjuryScreen), findsOneWidget);

    Navigator.of(tester.element(find.byType(BodyInjuryScreen))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bảng Chiến Thuật 2D'));
    await tester.pumpAndSettle();
    expect(find.byType(TacticalBoardListScreen), findsOneWidget);

    Navigator.of(tester.element(find.byType(TacticalBoardListScreen))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trợ Lý HLV Ảo (AI Coach)'));
    await tester.pumpAndSettle();
    expect(find.byType(AiCoachScreen), findsOneWidget);
  });
}
