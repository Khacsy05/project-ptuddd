/// Nhật ký trận đấu / buổi tập.
/// Khớp bảng `match_journals`: date, match_type, rating, goals, assists,
/// review_content, image_url.
/// Mở rộng v2 (Hà Văn Phong): opponent, score_for, score_against,
/// minutes_played, position, is_home, tags.
class MatchJournal {
  final int? id;
  final String userId;
  final DateTime date;
  final String matchType;
  final int rating;
  final int goals;
  final int assists;
  final String? reviewContent;
  final String? imageUrl;
  final DateTime? createdAt;

  /// Tên đội đối thủ (chỉ dùng cho Trận đấu).
  final String? opponent;

  /// Tỉ số của đội mình / đội đối thủ.
  final int? scoreFor;
  final int? scoreAgainst;

  /// Số phút cầu thủ có mặt trên sân.
  final int? minutesPlayed;

  /// Vị trí đá trong trận này (có thể khác vị trí sở trường ở hồ sơ).
  final String? position;

  /// true = sân nhà, false = sân khách, null = không ghi.
  final bool? isHome;

  /// Thẻ tình huống tự đánh giá (xem [strengthTags], [weaknessTags]).
  final List<String> tags;

  static const types = ['Trận đấu', 'Buổi tập'];
  static const positions = ['Tiền đạo', 'Tiền vệ', 'Hậu vệ', 'Thủ môn'];

  /// Thẻ điểm mạnh — pha xử lý làm tốt.
  static const strengthTags = [
    'Dứt điểm tốt',
    'Chuyền chính xác',
    'Rê bóng qua người',
    'Pressing tốt',
    'Chọn vị trí tốt',
    'Thắng tranh chấp',
    'Đánh đầu tốt',
    'Bền bỉ cả trận',
  ];

  /// Thẻ điểm yếu — lỗi cần khắc phục.
  static const weaknessTags = [
    'Mất bóng',
    'Chuyền hỏng',
    'Dứt điểm vội',
    'Chậm lùi về',
    'Mất tập trung',
    'Thua tranh chấp',
    'Hụt hơi cuối trận',
    'Phạm lỗi không cần thiết',
  ];
  static const sorts = ['Ngày mới nhất', 'Sao cao nhất', 'Nhiều bàn nhất'];

  static List<MatchJournal> sorted(List<MatchJournal> items, String mode) {
    final result = List<MatchJournal>.from(items);
    switch (mode) {
      case 'Sao cao nhất':
        result.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Nhiều bàn nhất':
        result.sort((a, b) => b.goals.compareTo(a.goals));
      default:
        result.sort((a, b) => b.date.compareTo(a.date));
    }
    return result;
  }

  const MatchJournal({
    this.id,
    required this.userId,
    required this.date,
    this.matchType = 'Trận đấu',
    required this.rating,
    this.goals = 0,
    this.assists = 0,
    this.reviewContent,
    this.imageUrl,
    this.createdAt,
    this.opponent,
    this.scoreFor,
    this.scoreAgainst,
    this.minutesPlayed,
    this.position,
    this.isHome,
    this.tags = const [],
  });

  bool get hasScore => scoreFor != null && scoreAgainst != null;

  /// 'Thắng' / 'Hòa' / 'Thua', hoặc null nếu chưa ghi tỉ số.
  String? get result {
    if (!hasScore) return null;
    if (scoreFor! > scoreAgainst!) return 'Thắng';
    if (scoreFor! < scoreAgainst!) return 'Thua';
    return 'Hòa';
  }

  /// Ví dụ: "3 - 1".
  String? get scoreLabel => hasScore ? '$scoreFor - $scoreAgainst' : null;

  bool get hasOpponent => (opponent ?? '').trim().isNotEmpty;

  /// Khóa so sánh đối thủ: bỏ khoảng trắng thừa, không phân biệt hoa thường.
  static String normalizeOpponent(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  static const _accents = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  /// Khóa tìm kiếm: như [normalizeOpponent] và bỏ dấu tiếng Việt,
  /// để gõ "bach khoa" vẫn tìm thấy "Bách Khoa".
  static String searchKey(String text) {
    final buf = StringBuffer();
    for (final ch in normalizeOpponent(text).split('')) {
      var out = ch;
      for (final e in _accents.entries) {
        if (e.value.contains(ch)) {
          out = e.key;
          break;
        }
      }
      buf.write(out);
    }
    return buf.toString();
  }

  List<String> get strengths =>
      tags.where((t) => strengthTags.contains(t)).toList();
  List<String> get weaknesses =>
      tags.where((t) => weaknessTags.contains(t)).toList();

  MatchJournal copyWith({
    int? id,
    String? imageUrl,
    List<String>? tags,
  }) {
    return MatchJournal(
      id: id ?? this.id,
      userId: userId,
      date: date,
      matchType: matchType,
      rating: rating,
      goals: goals,
      assists: assists,
      reviewContent: reviewContent,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt,
      opponent: opponent,
      scoreFor: scoreFor,
      scoreAgainst: scoreAgainst,
      minutesPlayed: minutesPlayed,
      position: position,
      isHome: isHome,
      tags: tags ?? this.tags,
    );
  }

  String get dateIso {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get dateLabel {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  bool get needsReview => rating >= 1 && rating <= 2;

  factory MatchJournal.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date']?.toString();
    return MatchJournal(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id'] as String? ?? '',
      date: rawDate == null ? DateTime.now() : DateTime.parse(rawDate),
      matchType: json['match_type'] as String? ?? 'Trận đấu',
      rating: (json['rating'] as num?)?.toInt() ?? 1,
      goals: (json['goals'] as num?)?.toInt() ?? 0,
      assists: (json['assists'] as num?)?.toInt() ?? 0,
      reviewContent: json['review_content'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      opponent: json['opponent'] as String?,
      scoreFor: (json['score_for'] as num?)?.toInt(),
      scoreAgainst: (json['score_against'] as num?)?.toInt(),
      minutesPlayed: (json['minutes_played'] as num?)?.toInt(),
      position: json['position'] as String?,
      isHome: json['is_home'] as bool?,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }

  /// Các cột mở rộng v2 (cần chạy migration `Database/migrations/
  /// 2026_12_match_journal_v2.sql`).
  static const v2Columns = [
    'opponent',
    'score_for',
    'score_against',
    'minutes_played',
    'position',
    'is_home',
    'tags',
  ];

  /// Insert/update. Bỏ `id` khi tạo mới để DB tự sinh.
  /// Cột v2 luôn được gửi (kể cả null) để khi sửa có thể xóa giá trị cũ.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': dateIso,
      'match_type': matchType,
      'rating': rating,
      'goals': goals,
      'assists': assists,
      'review_content': reviewContent,
      'image_url': imageUrl,
      'opponent': hasOpponent ? opponent!.trim() : null,
      'score_for': scoreFor,
      'score_against': scoreAgainst,
      'minutes_played': minutesPlayed,
      'position': position,
      'is_home': isHome,
      'tags': tags,
    };
  }
}
