import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/views/body_injury_screen.dart';
import 'package:src/features/extensions/extension_hub_section.dart';

void main() {
  testWidgets(
      'ExtensionHubSection hiển thị lối tắt Sổ Tay Thể Trạng & Chấn Thương và mở được màn hình',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ExtensionHubSection()),
        ),
      ),
    );

    expect(find.text('Sổ Tay Thể Trạng & Chấn Thương'), findsOneWidget);

    await tester.tap(find.text('Sổ Tay Thể Trạng & Chấn Thương'));
    await tester.pumpAndSettle();

    expect(find.byType(BodyInjuryScreen), findsOneWidget);
  });
}
