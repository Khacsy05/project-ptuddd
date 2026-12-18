import 'match_journal.dart';

/// Phân tích riêng của Phân hệ 4 (Hà Văn Phong): đối đầu theo từng đối thủ
/// và thẻ tình huống lặp lại. Không tính tổng toàn bộ (phần đó thuộc
/// Phân hệ 5 - Analytics).

/// Thành tích khi gặp một đối thủ cụ thể.
class HeadToHead {
  final String opponent;
  final List<MatchJournal> matches;

  const HeadToHead({required this.opponent, required this.matches});

  int get played => matches.length;
  int get wins => matches.where((m) => m.result == 'Thắng').length;
  int get draws => matches.where((m) => m.result == 'Hòa').length;
  int get losses => matches.where((m) => m.result == 'Thua').length;

  /// Số trận đã ghi tỉ số (để tính thắng/hòa/thua).
  int get scored => matches.where((m) => m.hasScore).length;

  int get goals => matches.fold(0, (s, m) => s + m.goals);
  int get assists => matches.fold(0, (s, m) => s + m.assists);
  int get teamGoalsFor => matches.fold(0, (s, m) => s + (m.scoreFor ?? 0));
  int get teamGoalsAgainst =>
      matches.fold(0, (s, m) => s + (m.scoreAgainst ?? 0));

  double get avgRating => played == 0
      ? 0
      : matches.fold(0, (s, m) => s + m.rating) / played;

  /// Tỉ lệ thắng trên số trận có tỉ số, 0–100.
  int get winRate => scored == 0 ? 0 : (wins * 100 / scored).round();
}

class TagCount {
  final String tag;
  final int count;
  const TagCount(this.tag, this.count);

  @override
  String toString() => '$tag×$count';
}

class MatchInsights {
  MatchInsights._();

  /// Chỉ lấy Trận đấu có tên đối thủ.
  static Iterable<MatchJournal> _withOpponent(List<MatchJournal> items) =>
      items.where((m) => m.matchType == 'Trận đấu' && m.hasOpponent);

  /// Lịch sử đối đầu với [opponent] (so khớp không phân biệt hoa thường),
  /// trận mới nhất trước.
  static HeadToHead headToHead(List<MatchJournal> items, String opponent) {
    final key = MatchJournal.normalizeOpponent(opponent);
    final matches = _withOpponent(items)
        .where((m) => MatchJournal.normalizeOpponent(m.opponent!) == key)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final displayName = matches.isEmpty ? opponent.trim() : matches.first.opponent!.trim();
    return HeadToHead(opponent: displayName, matches: matches);
  }

  /// Tất cả đối thủ đã gặp, gặp nhiều nhất trước; hòa thì theo tên.
  static List<HeadToHead> allOpponents(List<MatchJournal> items) {
    final groups = <String, List<MatchJournal>>{};
    for (final m in _withOpponent(items)) {
      groups.putIfAbsent(MatchJournal.normalizeOpponent(m.opponent!), () => []).add(m);
    }
    final result = groups.values.map((list) {
      list.sort((a, b) => b.date.compareTo(a.date));
      return HeadToHead(opponent: list.first.opponent!.trim(), matches: list);
    }).toList()
      ..sort((a, b) {
        final byPlayed = b.played.compareTo(a.played);
        return byPlayed != 0 ? byPlayed : a.opponent.compareTo(b.opponent);
      });
    return result;
  }

  /// Danh sách tên đối thủ (không trùng) để gợi ý khi nhập form.
  static List<String> opponentNames(List<MatchJournal> items) =>
      allOpponents(items).map((h) => h.opponent).toList();

  /// Thẻ xuất hiện từ [minCount] lần trở lên trong [lastN] nhật ký gần nhất.
  /// [pool] giới hạn loại thẻ (mặc định: thẻ điểm yếu).
  static List<TagCount> recurringTags(
    List<MatchJournal> items, {
    int lastN = 5,
    int minCount = 2,
    List<String> pool = MatchJournal.weaknessTags,
  }) {
    final recent = List<MatchJournal>.from(items)
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        if (byDate != 0) return byDate;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
    final counts = <String, int>{};
    for (final m in recent.take(lastN)) {
      for (final t in m.tags.toSet()) {
        if (pool.contains(t)) counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final result = counts.entries
        .where((e) => e.value >= minCount)
        .map((e) => TagCount(e.key, e.value))
        .toList()
      ..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0 ? byCount : pool.indexOf(a.tag).compareTo(pool.indexOf(b.tag));
      });
    return result;
  }
}
