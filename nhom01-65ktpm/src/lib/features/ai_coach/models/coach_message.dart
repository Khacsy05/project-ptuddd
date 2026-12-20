/// Một tin nhắn trong hội thoại với Trợ lý HLV Ảo (`coach_messages`).
class CoachMessage {
  static const String roleUser = 'user';
  static const String roleCoach = 'coach';
  static const String sourceCloudAi = 'ai_cloud';
  static const String sourceSmartCoach = 'smart_coach';

  final int? id;
  final String userId;
  final String role;
  final String content;
  final String source;
  final DateTime createdAt;

  CoachMessage({
    this.id,
    required this.userId,
    required this.role,
    required this.content,
    this.source = sourceSmartCoach,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isUser => role == roleUser;
  bool get isCloudAi => source == sourceCloudAi;

  factory CoachMessage.fromJson(Map<String, dynamic> json) {
    final parsedSource = json['source']?.toString();
    return CoachMessage(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id']?.toString() ?? '',
      role: json['role']?.toString() == roleUser ? roleUser : roleCoach,
      content: json['content']?.toString() ?? '',
      source: parsedSource == sourceCloudAi ? sourceCloudAi : sourceSmartCoach,
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'content': content,
      'source': source,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
