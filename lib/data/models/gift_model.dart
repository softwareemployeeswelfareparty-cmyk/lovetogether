import 'dart:convert';

class GiftCatalogModel {
  final String id;
  final String nameEn;
  final String nameTa;
  final String giftType; // consumable, growing, keepsake, timed
  final int costCoins;
  final int totalPortions;
  final String emoji;
  final String? descriptionEn;
  final String? descriptionTa;

  GiftCatalogModel({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.giftType,
    required this.costCoins,
    this.totalPortions = 1,
    required this.emoji,
    this.descriptionEn,
    this.descriptionTa,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name_en': nameEn,
    'name_ta': nameTa,
    'gift_type': giftType,
    'cost_coins': costCoins,
    'total_portions': totalPortions,
    'emoji': emoji,
    'description_en': descriptionEn,
    'description_ta': descriptionTa,
  };

  factory GiftCatalogModel.fromMap(Map<String, dynamic> map) => GiftCatalogModel(
    id: map['id']?.toString() ?? '',
    nameEn: map['name_en']?.toString() ?? '',
    nameTa: map['name_ta']?.toString() ?? '',
    giftType: map['gift_type']?.toString() ?? 'keepsake',
    costCoins: (map['cost_coins'] as num?)?.toInt() ?? 50,
    totalPortions: (map['total_portions'] as num?)?.toInt() ?? 1,
    emoji: map['emoji']?.toString() ?? '🎁',
    descriptionEn: map['description_en']?.toString(),
    descriptionTa: map['description_ta']?.toString(),
  );
}

class GiftSentModel {
  final String id;
  final String pairId;
  final String senderId;
  final String recipientId;
  final String? catalogId;
  final String giftName;
  final String giftType;
  final String? message;
  final int totalPortions;
  final int portionsRemaining;
  final bool isUnwrapped;
  final DateTime? unlockAt;
  final bool feedsPet;
  final DateTime createdAt;

  GiftSentModel({
    required this.id,
    required this.pairId,
    required this.senderId,
    required this.recipientId,
    this.catalogId,
    required this.giftName,
    required this.giftType,
    this.message,
    this.totalPortions = 1,
    this.portionsRemaining = 1,
    this.isUnwrapped = false,
    this.unlockAt,
    this.feedsPet = true,
    required this.createdAt,
  });

  bool get isReadyToOpen {
    if (unlockAt == null) return true;
    return DateTime.now().isAfter(unlockAt!);
  }

  GiftSentModel copyWith({
    int? portionsRemaining,
    bool? isUnwrapped,
  }) => GiftSentModel(
    id: id,
    pairId: pairId,
    senderId: senderId,
    recipientId: recipientId,
    catalogId: catalogId,
    giftName: giftName,
    giftType: giftType,
    message: message,
    totalPortions: totalPortions,
    portionsRemaining: portionsRemaining ?? this.portionsRemaining,
    isUnwrapped: isUnwrapped ?? this.isUnwrapped,
    unlockAt: unlockAt,
    feedsPet: feedsPet,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'sender_id': senderId,
    'recipient_id': recipientId,
    'catalog_id': catalogId,
    'gift_name': giftName,
    'gift_type': giftType,
    'message': message,
    'total_portions': totalPortions,
    'portions_remaining': portionsRemaining,
    'is_unwrapped': isUnwrapped,
    'unlock_at': unlockAt?.toIso8601String(),
    'feeds_pet': feedsPet,
    'created_at': createdAt.toIso8601String(),
  };

  factory GiftSentModel.fromMap(Map<String, dynamic> map) => GiftSentModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    senderId: map['sender_id']?.toString() ?? '',
    recipientId: map['recipient_id']?.toString() ?? '',
    catalogId: map['catalog_id']?.toString(),
    giftName: map['gift_name']?.toString() ?? 'Gift',
    giftType: map['gift_type']?.toString() ?? 'consumable',
    message: map['message']?.toString(),
    totalPortions: (map['total_portions'] as num?)?.toInt() ?? 1,
    portionsRemaining: (map['portions_remaining'] as num?)?.toInt() ?? 1,
    isUnwrapped: map['is_unwrapped'] == true,
    unlockAt: map['unlock_at'] != null ? DateTime.tryParse(map['unlock_at'].toString()) : null,
    feedsPet: map['feeds_pet'] != false,
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class CoinLedgerModel {
  final String id;
  final String userId;
  final int amount;
  final int balanceAfter;
  final String source;
  final DateTime createdAt;

  CoinLedgerModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.balanceAfter,
    required this.source,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'amount': amount,
    'balance_after': balanceAfter,
    'source': source,
    'created_at': createdAt.toIso8601String(),
  };

  factory CoinLedgerModel.fromMap(Map<String, dynamic> map) => CoinLedgerModel(
    id: map['id']?.toString() ?? '',
    userId: map['user_id']?.toString() ?? '',
    amount: (map['amount'] as num?)?.toInt() ?? 0,
    balanceAfter: (map['balance_after'] as num?)?.toInt() ?? 0,
    source: map['source']?.toString() ?? 'rewarded_ad',
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class OpenWhenLetterModel {
  final String id;
  final String pairId;
  final String senderId;
  final String recipientId;
  final String topicLabel;
  final String letterText;
  final bool isOpened;
  final DateTime? openedAt;
  final DateTime createdAt;

  OpenWhenLetterModel({
    required this.id,
    required this.pairId,
    required this.senderId,
    required this.recipientId,
    required this.topicLabel,
    required this.letterText,
    this.isOpened = false,
    this.openedAt,
    required this.createdAt,
  });

  OpenWhenLetterModel copyWith({bool? isOpened, DateTime? openedAt}) => OpenWhenLetterModel(
    id: id,
    pairId: pairId,
    senderId: senderId,
    recipientId: recipientId,
    topicLabel: topicLabel,
    letterText: letterText,
    isOpened: isOpened ?? this.isOpened,
    openedAt: openedAt ?? this.openedAt,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'sender_id': senderId,
    'recipient_id': recipientId,
    'topic_label': topicLabel,
    'letter_text': letterText,
    'is_opened': isOpened,
    'opened_at': openedAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  factory OpenWhenLetterModel.fromMap(Map<String, dynamic> map) => OpenWhenLetterModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    senderId: map['sender_id']?.toString() ?? '',
    recipientId: map['recipient_id']?.toString() ?? '',
    topicLabel: map['topic_label']?.toString() ?? 'Open when...',
    letterText: map['letter_text']?.toString() ?? '',
    isOpened: map['is_opened'] == true,
    openedAt: map['opened_at'] != null ? DateTime.tryParse(map['opened_at'].toString()) : null,
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}
