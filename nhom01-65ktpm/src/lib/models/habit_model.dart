enum HabitCategory {
  technical, // Kỹ thuật bóng đá
  fitness,   // Thể lực
  nutrition, // Dinh dưỡng
}

enum HabitType {
  quantitative, // Định lượng (số lần, km, lít nước, phút)
  qualitative,  // Định tính (đã làm / chưa làm: check-in)
}

class HabitModel {
  final String id;
  final String? userId;
  String title;
  String description;
  HabitCategory category;
  HabitType type;

  // Dành cho định lượng (vd: targetValue = 500, unit = "lần" / targetValue = 3.0, unit = "lít")
  double targetValue;
  double currentValue;
  String unit;

  // Trạng thái hoàn thành cho ngày đang chọn
  bool isCompletedToday;
  int colorValue;
  String iconName;

  HabitModel({
    required this.id,
    this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    this.targetValue = 1,
    this.currentValue = 0,
    this.unit = '',
    this.isCompletedToday = false,
    this.colorValue = 4280209793,
    this.iconName = 'sports_soccer',
  });

  static String categoryToString(HabitCategory category) {
    switch (category) {
      case HabitCategory.technical:
        return 'Kỹ thuật';
      case HabitCategory.fitness:
        return 'Thể lực';
      case HabitCategory.nutrition:
        return 'Dinh dưỡng';
    }
  }

  static HabitCategory categoryFromString(String? str) {
    if (str == null) return HabitCategory.technical;
    final lower = str.toLowerCase().trim();
    if (lower.contains('thể lực') || lower == 'fitness') {
      return HabitCategory.fitness;
    }
    if (lower.contains('dinh dưỡng') || lower == 'nutrition') {
      return HabitCategory.nutrition;
    }
    return HabitCategory.technical;
  }

  factory HabitModel.fromJson(Map<String, dynamic> json, [Map<String, dynamic>? logJson]) {
    final target = (json['target_value'] as num?)?.toDouble() ?? 1.0;
    final unitVal = json['unit']?.toString() ?? 'lần';
    final hasType = target > 1 || (unitVal != 'lần' && unitVal != 'phiên' && unitVal != 'bữa' && unitVal != 'đêm');

    final actual = (logJson?['actual_value'] as num?)?.toDouble() ?? 0.0;
    final completed = (logJson?['is_completed'] as bool?) ?? false;

    return HabitModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: categoryFromString(json['category']?.toString()),
      type: hasType ? HabitType.quantitative : HabitType.qualitative,
      targetValue: target,
      currentValue: actual,
      unit: unitVal,
      isCompletedToday: completed,
      colorValue: ((json['color_value'] as num?)?.toInt() ?? 4280209793).toUnsigned(32),
      iconName: json['icon_name']?.toString() ?? 'sports_soccer',
    );
  }

  Map<String, dynamic> toJson(String userId) {
    final map = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'category': categoryToString(category),
      'target_value': targetValue.round(),
      'unit': unit.isEmpty ? (type == HabitType.quantitative ? 'lần' : 'lần') : unit,
      'color_value': colorValue.toSigned(32),
      'icon_name': iconName,
    };
    final parsedId = int.tryParse(id);
    if (parsedId != null && parsedId > 0) {
      map['id'] = parsedId;
    }
    return map;
  }

  HabitModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    HabitCategory? category,
    HabitType? type,
    double? targetValue,
    double? currentValue,
    String? unit,
    bool? isCompletedToday,
    int? colorValue,
    String? iconName,
  }) {
    return HabitModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
    );
  }
}
