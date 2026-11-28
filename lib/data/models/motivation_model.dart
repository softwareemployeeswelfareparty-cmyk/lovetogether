class EncouragementModel {
  final String id;
  final String pairType;
  final String textEn;
  final String textTa;
  final String category;

  EncouragementModel({
    required this.id,
    required this.pairType,
    required this.textEn,
    required this.textTa,
    this.category = 'daily',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_type': pairType,
    'text_en': textEn,
    'text_ta': textTa,
    'category': category,
  };

  factory EncouragementModel.fromMap(Map<String, dynamic> map) => EncouragementModel(
    id: map['id']?.toString() ?? '',
    pairType: map['pair_type']?.toString() ?? 'love',
    textEn: map['text_en']?.toString() ?? '',
    textTa: map['text_ta']?.toString() ?? '',
    category: map['category']?.toString() ?? 'daily',
  );
}

class WinModel {
  final String id;
  final String pairId;
  final String userId;
  final String title;
  final int cheersCount;
  final DateTime createdAt;

  WinModel({
    required this.id,
    required this.pairId,
    required this.userId,
    required this.title,
    this.cheersCount = 0,
    required this.createdAt,
  });

  WinModel copyWith({int? cheersCount}) => WinModel(
    id: id,
    pairId: pairId,
    userId: userId,
    title: title,
    cheersCount: cheersCount ?? this.cheersCount,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'user_id': userId,
    'title': title,
    'cheers_count': cheersCount,
    'created_at': createdAt.toIso8601String(),
  };

  factory WinModel.fromMap(Map<String, dynamic> map) => WinModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    userId: map['user_id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    cheersCount: (map['cheers_count'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class BigDayCardModel {
  final String id;
  final String pairId;
  final String senderId;
  final String eventTitle;
  final DateTime scheduledFor;
  final String allTheBestMsg;
  final String proudOfYouMsg;
  final bool isSent;

  BigDayCardModel({
    required this.id,
    required this.pairId,
    required this.senderId,
    required this.eventTitle,
    required this.scheduledFor,
    required this.allTheBestMsg,
    required this.proudOfYouMsg,
    this.isSent = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'sender_id': senderId,
    'event_title': eventTitle,
    'scheduled_for': scheduledFor.toIso8601String(),
    'all_the_best_msg': allTheBestMsg,
    'proud_of_you_msg': proudOfYouMsg,
    'is_sent': isSent,
  };

  factory BigDayCardModel.fromMap(Map<String, dynamic> map) => BigDayCardModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    senderId: map['sender_id']?.toString() ?? '',
    eventTitle: map['event_title']?.toString() ?? '',
    scheduledFor: DateTime.tryParse(map['scheduled_for']?.toString() ?? '') ?? DateTime.now(),
    allTheBestMsg: map['all_the_best_msg']?.toString() ?? '',
    proudOfYouMsg: map['proud_of_you_msg']?.toString() ?? '',
    isSent: map['is_sent'] == true,
  );
}
