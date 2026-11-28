class MoodCheckinModel {
  final String id;
  final String pairId;
  final String userId;
  final String moodEmoji;
  final String moodLabel;
  final String oneLineNote;
  final String? questionResponse;
  final DateTime checkinDate;
  final DateTime createdAt;

  MoodCheckinModel({
    required this.id,
    required this.pairId,
    required this.userId,
    required this.moodEmoji,
    required this.moodLabel,
    required this.oneLineNote,
    this.questionResponse,
    required this.checkinDate,
    required this.createdAt,
  });

  factory MoodCheckinModel.fromJson(Map<String, dynamic> json) {
    return MoodCheckinModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      userId: json['user_id'] as String,
      moodEmoji: json['mood_emoji'] as String? ?? '😊',
      moodLabel: json['mood_label'] as String? ?? 'Happy',
      oneLineNote: json['one_line_note'] as String? ?? '',
      questionResponse: json['question_response'] as String?,
      checkinDate: json['checkin_date'] != null
          ? DateTime.parse(json['checkin_date'] as String)
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pair_id': pairId,
      'user_id': userId,
      'mood_emoji': moodEmoji,
      'mood_label': moodLabel,
      'one_line_note': oneLineNote,
      if (questionResponse != null) 'question_response': questionResponse,
      'checkin_date': checkinDate.toIso8601String().split('T').first,
    };
  }
}
