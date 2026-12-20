import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/models/body_metric_log.dart';
import 'package:src/features/body_injury/models/injury_log.dart';
import 'package:src/features/body_injury/services/body_injury_service.dart';
import 'package:src/features/body_injury/views/body_injury_screen.dart';

class _FakeBodyInjuryService extends BodyInjuryService {
  final List<BodyMetricLog> metrics;
  final List<InjuryLog> injuries;
  int saveMetricCalls = 0;
  int markRecoveredCalls = 0;

  _FakeBodyInjuryService({
    List<BodyMetricLog>? metrics,
    List<InjuryLog>? injuries,
  })  : metrics = List.of(metrics ?? []),
        injuries = List.of(injuries ?? []);

  @override
  Future<List<BodyMetricLog>> listMetrics(String userId) async =>
      List.of(metrics);

  @override
  Future<BodyMetricLog> saveMetric(BodyMetricLog log) async {
    saveMetricCalls++;
    if (log.id == null) {
      final created = log.copyWith(id: metrics.length + 100);
      metrics.insert(0, created);
      return created;
    }
    final idx = metrics.indexWhere((m) => m.id == log.id);
    if (idx >= 0) metrics[idx] = log;
    return log;
  }

  @override
  Future<void> deleteMetric(int id) async {
    metrics.removeWhere((m) => m.id == id);
  }

  @override
  Future<List<InjuryLog>> listInjuries(String userId) async =>
      List.of(injuries);

  @override
  Future<InjuryLog> saveInjury(InjuryLog injury) async {
    if (injury.id == null) {
      final created = injury.copyWith(id: injuries.length + 200);
      injuries.insert(0, created);
      return created;
    }
    final idx = injuries.indexWhere((i) => i.id == injury.id);
    if (idx >= 0) injuries[idx] = injury;
    return injury;
  }

  @override
  Future<InjuryLog> markRecovered(
    InjuryLog injury, {
    DateTime? recoveredDate,
  }) async {
    markRecoveredCalls++;
    final updated = BodyInjuryService.buildRecoveredCopy(
      injury,
      recoveredDate: recoveredDate ?? DateTime(2026, 12, 20),
    );
    return saveInjury(updated);
  }

  @override
  Future<void> deleteInjury(int id) async {
    injuries.removeWhere((i) => i.id == id);
  }
}

class _FailingBodyInjuryService extends BodyInjuryService {
  @override
  Future<List<BodyMetricLog>> listMetrics(String userId) async {
    throw StateError('Mất kết nối dữ liệu');
  }

  @override
  Future<List<InjuryLog>> listInjuries(String userId) async => [];
}

void main() {
  _FakeBodyInjuryService createSeededService() {
    return _FakeBodyInjuryService(
      metrics: [
        BodyMetricLog(
          id: 1,
          userId: 'u1',
          recordedDate: DateTime(2026, 12, 20),
          weightKg: 68.0,
          heightCm: 175.0,
          readinessScore: 5,
          sleepHours: 8.0,
          note: 'Cơ thể sung sức',
        ),
      ],
      injuries: [
        InjuryLog(
          id: 10,
          userId: 'u1',
          title: 'Lật cổ chân phải',
          bodyPart: 'Cổ chân',
          severity: 'Trung bình',
          status: 'Đang hồi phục',
          injuredDate: DateTime(2026, 12, 18),
        ),
        InjuryLog(
          id: 11,
          userId: 'u1',
          title: 'Căng bắp chân trái',
          bodyPart: 'Bắp chân',
          severity: 'Nhẹ',
          status: 'Đã hồi phục',
          injuredDate: DateTime(2026, 12, 10),
          recoveredDate: DateTime(2026, 12, 14),
        ),
      ],
    );
  }

  testWidgets('hiển thị thẻ tóm tắt BMI và danh sách chỉ số cơ thể', (tester) async {
    final service = createSeededService();

    await tester.pumpWidget(
      MaterialApp(
        home: BodyInjuryScreen(service: service, userId: 'u1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thể Trạng & Chấn Thương'), findsOneWidget);
    expect(find.text('22.2'), findsWidgets);
    expect(find.text('Cân đối'), findsWidgets);
    expect(find.text('Đang hồi phục: 1'), findsOneWidget);
    expect(find.text('Cơ thể sung sức'), findsOneWidget);
  });

  testWidgets('chặn lưu chỉ số khi cân nặng ngoài khoảng 25..200 kg', (tester) async {
    final service = createSeededService();

    await tester.pumpWidget(
      MaterialApp(
        home: BodyInjuryScreen(service: service, userId: 'u1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ghi chỉ số'));
    await tester.pumpAndSettle();

    final weightField = find.byKey(const Key('metric_weight_field'));
    await tester.enterText(weightField, '10');
    await tester.tap(find.byKey(const Key('metric_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Cân nặng phải từ 25 đến 200 kg'), findsOneWidget);
    expect(service.saveMetricCalls, 0);
  });

  testWidgets('chuyển tab Chấn thương, lọc và đánh dấu đã hồi phục', (tester) async {
    final service = createSeededService();

    await tester.pumpWidget(
      MaterialApp(
        home: BodyInjuryScreen(service: service, userId: 'u1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chấn thương'));
    await tester.pumpAndSettle();

    expect(find.text('Lật cổ chân phải'), findsOneWidget);
    expect(find.text('Căng bắp chân trái'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Đang hồi phục'));
    await tester.pumpAndSettle();

    expect(find.text('Lật cổ chân phải'), findsOneWidget);
    expect(find.text('Căng bắp chân trái'), findsNothing);

    await tester.tap(find.text('Đánh dấu đã hồi phục'));
    await tester.pumpAndSettle();

    expect(service.markRecoveredCalls, 1);
    expect(find.text('Đang hồi phục: 0'), findsOneWidget);
  });

  testWidgets('hiển thị nút Thử lại khi service lỗi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BodyInjuryScreen(
          service: _FailingBodyInjuryService(),
          userId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thử lại'), findsOneWidget);
  });
}
