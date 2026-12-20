import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/models/body_metric_log.dart';
import 'package:src/features/body_injury/models/injury_log.dart';
import 'package:src/features/body_injury/services/body_injury_service.dart';

void main() {
  test('BodyInjuryService ném StateError khi Supabase chưa khởi tạo hoặc userId rỗng', () async {
    final service = BodyInjuryService();
    await expectLater(service.listMetrics(''), throwsA(isA<StateError>()));
    await expectLater(service.listInjuries('user-1'), throwsA(isA<StateError>()));
    await expectLater(
      service.saveMetric(BodyMetricLog(
        userId: '',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 68,
        heightCm: 175,
      )),
      throwsA(isA<StateError>()),
    );
  });

  test('BodyInjuryService.summarize và buildRecoveredCopy xử lý chính xác', () {
    final metrics = [
      BodyMetricLog(
        id: 1,
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 18),
        weightKg: 69.0,
        heightCm: 175,
        readinessScore: 3,
        sleepHours: 6.5,
      ),
      BodyMetricLog(
        id: 2,
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 68.5,
        heightCm: 175,
        readinessScore: 5,
        sleepHours: 8,
      ),
    ];
    final active = InjuryLog(
      id: 1,
      userId: 'u1',
      title: 'Đau cổ chân',
      bodyPart: 'Cổ chân',
      severity: 'Nhẹ',
      status: 'Đang hồi phục',
      injuredDate: DateTime(2026, 12, 19),
    );
    final recovered = InjuryLog(
      id: 2,
      userId: 'u1',
      title: 'Căng bắp chân',
      bodyPart: 'Bắp chân',
      severity: 'Nhẹ',
      status: 'Đã hồi phục',
      injuredDate: DateTime(2026, 12, 10),
      recoveredDate: DateTime(2026, 12, 15),
    );

    final summary = BodyInjuryService.summarize(metrics, [active, recovered]);
    expect(summary.latestMetric?.weightKg, 68.5);
    expect(summary.activeInjuryCount, 1);

    final marked = BodyInjuryService.buildRecoveredCopy(
      active,
      recoveredDate: DateTime(2026, 12, 20),
    );
    expect(marked.status, 'Đã hồi phục');
    expect(marked.isActive, isFalse);
    expect(marked.recoveredDate, DateTime(2026, 12, 20));
  });
}
