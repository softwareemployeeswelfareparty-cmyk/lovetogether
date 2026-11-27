class ThoughtEntryModel {
  final String id;
  final String pairId;
  final String userId;
  final String thoughtText;
  final DateTime thoughtDate;
  final DateTime createdAt;

  ThoughtEntryModel({
    required this.id,
    required this.pairId,
    required this.userId,
    required this.thoughtText,
    required this.thoughtDate,
    required this.createdAt,
  });

  factory ThoughtEntryModel.fromJson(Map<String, dynamic> json) {
    return ThoughtEntryModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      userId: json['user_id'] as String,
      thoughtText: json['thought_text'] as String,
      thoughtDate: DateTime.parse(json['thought_date'] as String),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
