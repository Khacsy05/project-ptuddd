import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/screens/main_navigation_screen.dart';

void main() {
  testWidgets('MainNavigationScreen hiển thị 5 Tab chuẩn và chuyển đổi mượt mà', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(
          testTabs: [
            Center(child: Text('Nội dung Tab Kỷ luật')),
            Center(child: Text('Nội dung Tab Phiên tập')),
            Center(child: Text('Nội dung Tab Nhật ký')),
            Center(child: Text('Nội dung Tab Thống kê')),
            Center(child: Text('Nội dung Tab Hồ sơ')),
          ],
        ),
      ),
    );

    // Kiểm tra sự xuất hiện của 5 Tab Navigation Destination
    expect(find.text('Kỷ luật'), findsOneWidget);
    expect(find.text('Phiên tập'), findsOneWidget);
    expect(find.text('Nhật ký'), findsOneWidget);
    expect(find.text('Thống kê'), findsOneWidget);
    expect(find.text('Hồ sơ'), findsOneWidget);

    // Mặc định ở Tab 0: Kỷ luật
    expect(find.text('Nội dung Tab Kỷ luật'), findsOneWidget);

    // Chuyển sang Tab Phiên tập (Tab 1)
    await tester.tap(find.text('Phiên tập'));
    await tester.pump();
    expect(find.text('Nội dung Tab Phiên tập'), findsOneWidget);

    // Chuyển sang Tab Thống kê (Tab 3)
    await tester.tap(find.text('Thống kê'));
    await tester.pump();
    expect(find.text('Nội dung Tab Thống kê'), findsOneWidget);

    // Chuyển sang Tab Nhật ký (Tab 2)
    await tester.tap(find.text('Nhật ký'));
    await tester.pump();
    expect(find.text('Nội dung Tab Nhật ký'), findsOneWidget);

    // Chuyển sang Tab Hồ sơ (Tab 4)
    await tester.tap(find.text('Hồ sơ'));
    await tester.pump();
    expect(find.text('Nội dung Tab Hồ sơ'), findsOneWidget);
  });
}
