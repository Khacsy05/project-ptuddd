import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/habit_model.dart';
import 'package:src/models/habit_preset.dart';
import 'package:src/services/habit_service.dart';

void main() {
  group('Kiểm thử Đơn vị (Unit Test) - Phân hệ 2: Kỷ luật bài tập & Dashboard', () {
    test('1. HabitModel chuyển đổi JSON và parse Category/Type chuẩn xác', () {
      final json = {
        'id': 101,
        'user_id': 'test-uuid-baller',
        'title': 'Tâng bóng mu bàn chân',
        'category': 'Kỹ thuật',
        'target_value': 300,
        'unit': 'cái',
        'color_value': 4280209793,
        'icon_name': 'sports_soccer',
      };

      final log = {
        'actual_value': 300,
        'is_completed': true,
      };

      final habit = HabitModel.fromJson(json, log);

      expect(habit.id, equals('101'));
      expect(habit.title, equals('Tâng bóng mu bàn chân'));
      expect(habit.category, equals(HabitCategory.technical));
      expect(habit.type, equals(HabitType.quantitative));
      expect(habit.targetValue, equals(300.0));
      expect(habit.currentValue, equals(300.0));
      expect(habit.isCompletedToday, isTrue);

      final exportedJson = habit.toJson('test-uuid-baller');
      expect(exportedJson['id'], equals(101));
      expect(exportedJson['category'], equals('Kỹ thuật'));
      expect(exportedJson['target_value'], equals(300));
    });

    test('2. HabitModel xử lý categoryFromString và copyWith chính xác', () {
      expect(HabitModel.categoryFromString('Thể lực'), equals(HabitCategory.fitness));
      expect(HabitModel.categoryFromString('Dinh dưỡng'), equals(HabitCategory.nutrition));
      expect(HabitModel.categoryFromString('Kỹ thuật'), equals(HabitCategory.technical));
      expect(HabitModel.categoryFromString('khác'), equals(HabitCategory.technical));

      final original = HabitModel(
        id: '1',
        title: 'Chạy bền',
        description: 'Chạy 5km',
        category: HabitCategory.fitness,
        type: HabitType.quantitative,
        targetValue: 5.0,
        currentValue: 2.0,
        unit: 'km',
        isCompletedToday: false,
      );

      final updated = original.copyWith(
        currentValue: 5.0,
        isCompletedToday: true,
      );

      expect(updated.currentValue, equals(5.0));
      expect(updated.isCompletedToday, isTrue);
      expect(original.currentValue, equals(2.0)); // Immutability
    });

    test('3. HabitService danh sách seed mặc định đầy đủ 9 bài tập chuẩn 3 nhóm', () {
      final defaultHabits = HabitService.defaultSeedHabits;
      expect(defaultHabits.length, equals(9));

      final tech = defaultHabits.where((h) => h.category == HabitCategory.technical);
      final fit = defaultHabits.where((h) => h.category == HabitCategory.fitness);
      final nut = defaultHabits.where((h) => h.category == HabitCategory.nutrition);

      expect(tech.length, equals(3));
      expect(fit.length, equals(3));
      expect(nut.length, equals(3));
    });

    test('4. PresetRepository cung cấp kho gói bài tập mẫu phong phú', () {
      final presets = PresetRepository.presets;
      expect(presets.isNotEmpty, isTrue);

      for (final p in presets) {
        expect(p.title.isNotEmpty, isTrue);
        expect(p.habits.isNotEmpty, isTrue);
        for (final h in p.habits) {
          expect(h.title.isNotEmpty, isTrue);
          expect(h.targetValue, greaterThan(0));
        }
      }
    });
  });
}
