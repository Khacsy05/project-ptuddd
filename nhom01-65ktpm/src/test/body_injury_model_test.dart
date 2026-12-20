import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/models/body_metric_log.dart';
import 'package:src/features/body_injury/models/injury_log.dart';

void main() {
  group('BodyMetricLog', () {
    test('tính BMI và phân loại đúng chuẩn và chặn chiều cao/cân nặng <= 0', () {
      final fit = BodyMetricLog(
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 68.0,
        heightCm: 175.0,
        readinessScore: 5,
        sleepHours: 8.0,
      );
      expect(fit.bmi, closeTo(22.2, 0.05));
      expect(fit.bmiCategory, 'Cân đối');

      final invalidHeight = fit.copyWith(heightCm: 0);
      expect(invalidHeight.bmi, 0.0);
      expect(invalidHeight.bmiCategory, 'Chưa xác định');

      final invalidWeight = fit.copyWith(weightKg: -5);
      expect(invalidWeight.bmi, 0.0);
      expect(invalidWeight.bmiCategory, 'Chưa xác định');
    });

    test('toJson và fromJson khớp cột body_metric_logs và xử lý null note', () {
      final item = BodyMetricLog(
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 70.5,
        heightCm: 176.0,
        readinessScore: 4,
        sleepHours: 7.5,
        note: 'Cơ đùi hơi căng',
      );
      final map = item.toJson();
      expect(map.containsKey('id'), isFalse);
      expect(map['recorded_date'], '2026-12-20');
      expect(map['weight_kg'], 70.5);

      final parsed = BodyMetricLog.fromJson({...map, 'id': 3, 'note': null});
      expect(parsed.id, 3);
      expect(parsed.note, '');
      expect(parsed.dateLabel, '20/12/2026');
    });
  });

  group('InjuryLog', () {
    test('toJson/fromJson, clearRecoveredDate và filterByStatus', () {
      final active = InjuryLog(
        id: 1,
        userId: 'u1',
        title: 'Lật cổ chân phải',
        bodyPart: 'Cổ chân',
        severity: 'Trung bình',
        status: 'Đang hồi phục',
        injuredDate: DateTime(2026, 12, 18),
      );
      expect(active.isActive, isTrue);

      final recovered = active.copyWith(
        status: 'Đã hồi phục',
        recoveredDate: DateTime(2026, 12, 20),
      );
      expect(recovered.isActive, isFalse);
      expect(recovered.toJson()['recovered_date'], '2026-12-20');

      final reopened = recovered.copyWith(
        status: 'Đang hồi phục',
        clearRecoveredDate: true,
      );
      expect(reopened.recoveredDate, isNull);
      expect(reopened.toJson().containsKey('recovered_date'), isTrue);
      expect(reopened.toJson()['recovered_date'], isNull);

      final parsed = InjuryLog.fromJson({
        ...active.toJson(),
        'id': 2,
        'recovery_note': null,
        'recovered_date': null,
      });
      expect(parsed.recoveryNote, '');
      expect(parsed.recoveredDate, isNull);

      final list = [active, recovered];
      expect(InjuryLog.filterByStatus(list, 'Tất cả').length, 2);
      expect(InjuryLog.filterByStatus(list, 'Đang hồi phục').length, 1);
      expect(InjuryLog.filterByStatus(list, 'Đã hồi phục').length, 1);
    });
  });
}
