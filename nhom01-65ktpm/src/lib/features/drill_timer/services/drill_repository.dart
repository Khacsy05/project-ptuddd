import '../models/drill_item.dart';
import '../models/drill_presets.dart';

class DrillRepository {
  static final List<DrillItem> _customDrills = [];

  static List<DrillItem> get customDrills => List.unmodifiable(_customDrills);

  static List<DrillItem> getAllDrills() {
    return [..._customDrills, ...DrillPresets.defaultDrills];
  }

  static String _normalizeVietnamese(String input) {
    const withAccents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    final lower = input.toLowerCase().trim();
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final char = lower[i];
      final index = withAccents.indexOf(char);
      buffer.write(index != -1 ? withoutAccents[index] : char);
    }
    return buffer.toString();
  }

  static List<DrillItem> filterDrills({
    required String category,
    String query = '',
  }) {
    final normalizedQuery = _normalizeVietnamese(query);
    return getAllDrills().where((drill) {
      final matchesCategory =
          category == 'Tất cả' || drill.category == category;
      final normalizedTitle = _normalizeVietnamese(drill.title);
      final matchesQuery =
          normalizedQuery.isEmpty || normalizedTitle.contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  static bool isCustomDrill(String id) {
    return _customDrills.any((d) => d.id == id);
  }

  static void addCustomDrill(DrillItem drill) {
    _customDrills.insert(0, drill);
  }

  static void removeCustomDrill(String id) {
    _customDrills.removeWhere((d) => d.id == id);
  }
}
