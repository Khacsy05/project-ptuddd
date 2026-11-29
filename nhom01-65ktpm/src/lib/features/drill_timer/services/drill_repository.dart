import '../models/drill_item.dart';
import '../models/drill_presets.dart';

class DrillRepository {
  static final List<DrillItem> _customDrills = [];

  static List<DrillItem> get customDrills => List.unmodifiable(_customDrills);

  static List<DrillItem> getAllDrills() {
    return [..._customDrills, ...DrillPresets.defaultDrills];
  }

  static List<DrillItem> filterDrills({
    required String category,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return getAllDrills().where((drill) {
      final matchesCategory =
          category == 'Tất cả' || drill.category == category;
      final matchesQuery = normalizedQuery.isEmpty ||
          drill.title.toLowerCase().contains(normalizedQuery) ||
          drill.description.toLowerCase().contains(normalizedQuery);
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
