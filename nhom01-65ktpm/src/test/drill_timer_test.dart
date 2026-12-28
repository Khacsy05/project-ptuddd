import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/drill_timer/models/drill_item.dart';
import 'package:src/features/drill_timer/models/drill_session.dart';
import 'package:src/features/drill_timer/services/drill_repository.dart';
import 'package:src/features/drill_timer/services/drill_timer_service.dart';

void main() {
  group('Kiểm thử Đơn vị (Unit Test) - Phân hệ 3: Bộ đếm Phiên tập Huấn luyện', () {
    test('1. DrillItem định dạng thời gian và chuyển đổi JSON chuẩn xác', () {
      const drill = DrillItem(
        id: 'test_01',
        title: 'Tâng bóng 2 chân',
        category: 'Kỹ thuật',
        durationSeconds: 900,
        restSeconds: 60,
        sets: 3,
        description: 'Tâng bóng liên tục',
      );

      expect(drill.formattedDuration, equals('15:00'));
      expect(drill.formattedRestDuration, equals('01:00'));
      expect(drill.durationMinutes, equals(15));

      final json = drill.toJson();
      final restored = DrillItem.fromJson(json);

      expect(restored.id, equals('test_01'));
      expect(restored.title, equals('Tâng bóng 2 chân'));
      expect(restored.sets, equals(3));

      final updated = drill.copyWith(durationSeconds: 600, sets: 4);
      expect(updated.formattedDuration, equals('10:00'));
      expect(updated.sets, equals(4));
    });

    test('2. DrillSession chuyển đổi Supabase Map và định dạng hiển thị', () {
      final time = DateTime(2026, 12, 28, 18, 5);
      final session = DrillSession(
        id: 10,
        userId: 'user-123',
        drillName: 'Rê bóng dích dắc',
        durationMinutes: 20,
        setsCompleted: 3,
        createdAt: time,
      );

      expect(session.formattedDateTime, equals('28/12/2026 18:05'));
      expect(session.summaryText, equals('3 hiệp • 20 phút'));

      final map = session.toSupabaseMap();
      expect(map['user_id'], equals('user-123'));
      expect(map['drill_name'], equals('Rê bóng dích dắc'));
      expect(map['duration_minutes'], equals(20));
      expect(map['sets_completed'], equals(3));

      final fromMap = DrillSession.fromSupabaseMap({
        'id': 11,
        ...map,
      });
      expect(fromMap.id, equals(11));
      expect(fromMap.drillName, equals('Rê bóng dích dắc'));
    });

    test('3. DrillRepository tìm kiếm tiếng Việt không dấu và thêm/xóa bài tự tạo', () {
      final foundNoAccent = DrillRepository.filterDrills(
        category: 'Tất cả',
        query: 'tang bong',
      );
      expect(
        foundNoAccent.any((d) => d.title.contains('Tâng bóng')),
        isTrue,
      );

      final foundByCategory = DrillRepository.filterDrills(
        category: 'Thể lực',
        query: 'but toc',
      );
      expect(foundByCategory.isNotEmpty, isTrue);

      const custom = DrillItem(
        id: 'custom_unit_1',
        title: 'Đá ma 5v2 tốc độ',
        category: 'Kỹ thuật',
        durationSeconds: 600,
        sets: 2,
      );

      DrillRepository.addCustomDrill(custom);
      expect(DrillRepository.isCustomDrill('custom_unit_1'), isTrue);
      expect(
        DrillRepository.filterDrills(category: 'Tất cả', query: 'da ma').length,
        equals(1),
      );

      DrillRepository.removeCustomDrill('custom_unit_1');
      expect(DrillRepository.isCustomDrill('custom_unit_1'), isFalse);
    });

    test('4. DrillTimerService quản lý trạng thái và chuyển hiệp chuẩn xác', () {
      final service = DrillTimerService();
      const drill = DrillItem(
        id: 'timer_test',
        title: 'Sút cầu môn',
        category: 'Kỹ thuật',
        durationSeconds: 300,
        restSeconds: 45,
        sets: 2,
      );

      service.selectDrill(drill);
      expect(service.isIdle, isTrue);
      expect(service.formattedRemainingTime, equals('05:00'));
      expect(service.currentSet, equals(1));
      expect(service.totalSets, equals(2));

      service.adjustDurationMinutes(2);
      service.adjustSets(1);
      expect(service.formattedRemainingTime, equals('07:00'));
      expect(service.totalSets, equals(3));

      service.start();
      expect(service.isRunning, isTrue);

      service.pause();
      expect(service.isPaused, isTrue);

      service.resume();
      expect(service.isRunning, isTrue);

      service.nextSetOrFinish();
      expect(service.isResting, isTrue);
      expect(service.remainingSeconds, equals(45));

      service.skipRest();
      expect(service.isRunning, isTrue);
      expect(service.currentSet, equals(2));

      service.finishSessionEarly();
      expect(service.isCompleted, isTrue);

      service.reset();
      expect(service.isIdle, isTrue);
      expect(service.currentSet, equals(1));

      service.dispose();
    });
  });
}
