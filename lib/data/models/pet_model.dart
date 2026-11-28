import 'dart:convert';

enum PetType {
  heartPlant,
  kitten,
  starCreature,
}

extension PetTypeExtension on PetType {
  String get value {
    switch (this) {
      case PetType.heartPlant:
        return 'heart_plant';
      case PetType.kitten:
        return 'kitten';
      case PetType.starCreature:
        return 'star_creature';
    }
  }

  static PetType fromString(String val) {
    switch (val) {
      case 'kitten':
        return PetType.kitten;
      case 'star_creature':
        return PetType.starCreature;
      case 'heart_plant':
      default:
        return PetType.heartPlant;
    }
  }
}

class VirtualPetModel {
  final String id;
  final String pairId;
  final String name;
  final PetType petType;
  final String skin;
  final int stage; // 1: Baby/Sprout, 2: Day 7, 3: Day 30, 4: Day 100
  final int streakDays;
  final bool isSad; // Set true when streak breaks (never dies)
  final bool bothCheckedInToday; // Pet grows only when both check in
  final List<String> unlockedSkins;
  final int waterCount;
  final DateTime? lastNourishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  VirtualPetModel({
    required this.id,
    required this.pairId,
    required this.name,
    this.petType = PetType.heartPlant,
    this.skin = 'default',
    this.stage = 1,
    this.streakDays = 0,
    this.isSad = false,
    this.bothCheckedInToday = false,
    this.unlockedSkins = const ['default'],
    this.waterCount = 0,
    this.lastNourishedAt,
    this.createdAt,
    this.updatedAt,
  });

  /// Calculates stage strictly based on milestone requirements: Day 7 / 30 / 100
  static int stageFromStreak(int streak) {
    if (streak >= 100) return 4;
    if (streak >= 30) return 3;
    if (streak >= 7) return 2;
    return 1;
  }

  /// Calculates which skins should be unlocked based on streak milestones
  static List<String> availableSkinsForStreak(int streak) {
    final skins = ['default'];
    if (streak >= 7) skins.add('golden_glow');
    if (streak >= 30) skins.add('sakura_bloom');
    if (streak >= 100) skins.add('celestial_aura');
    return skins;
  }

  String get stageTitle {
    switch (stage) {
      case 1:
        return petType == PetType.heartPlant ? 'Sprout (முளை)' : 'Baby (குட்டி)';
      case 2:
        return petType == PetType.heartPlant ? 'Sapling (வளரும் செடி)' : 'Playful (துள்ளும் பருவம்)';
      case 3:
        return petType == PetType.heartPlant ? 'Blooming (பூக்கும் மலர்)' : 'Radiant (பேரன்பு பருவம்)';
      case 4:
      default:
        return petType == PetType.heartPlant ? 'Majestic Bloom (முழுமலர்)' : 'Guardian (காவல் தெய்வம்)';
    }
  }

  String get stageLabel => stageTitle;

  String get petEmoji {
    if (isSad) {
      switch (petType) {
        case PetType.heartPlant:
          return '🥀';
        case PetType.kitten:
          return '😿';
        case PetType.starCreature:
          return '🥺';
      }
    }

    switch (petType) {
      case PetType.heartPlant:
        if (skin == 'sakura_bloom') return stage >= 3 ? '🌸' : '🌱';
        if (skin == 'golden_glow') return '✨🌱';
        if (skin == 'celestial_aura') return '🌺✨';
        if (stage == 1) return '🌱';
        if (stage == 2) return '🌿';
        if (stage == 3) return '🌷';
        return '🌸';

      case PetType.kitten:
        if (skin == 'golden_glow') return '😺✨';
        if (stage == 1) return '🐱';
        if (stage == 2) return '😸';
        if (stage == 3) return '😻';
        return '🦁';

      case PetType.starCreature:
        if (skin == 'celestial_aura') return '🌟🪐';
        if (stage == 1) return '⭐';
        if (stage == 2) return '✨👾';
        if (stage == 3) return '🌟🛸';
        return '💫🦄';
    }
  }

  String get stageEmoji => petEmoji;

  bool get isThirsty => isSad;

  VirtualPetModel copyWith({
    String? id,
    String? pairId,
    String? name,
    PetType? petType,
    String? skin,
    int? stage,
    int? streakDays,
    bool? isSad,
    bool? bothCheckedInToday,
    List<String>? unlockedSkins,
    int? waterCount,
    DateTime? lastNourishedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VirtualPetModel(
      id: id ?? this.id,
      pairId: pairId ?? this.pairId,
      name: name ?? this.name,
      petType: petType ?? this.petType,
      skin: skin ?? this.skin,
      stage: stage ?? this.stage,
      streakDays: streakDays ?? this.streakDays,
      isSad: isSad ?? this.isSad,
      bothCheckedInToday: bothCheckedInToday ?? this.bothCheckedInToday,
      unlockedSkins: unlockedSkins ?? this.unlockedSkins,
      waterCount: waterCount ?? this.waterCount,
      lastNourishedAt: lastNourishedAt ?? this.lastNourishedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pair_id': pairId,
      'name': name,
      'pet_type': petType.value,
      'skin': skin,
      'stage': stage,
      'streak_days': streakDays,
      'is_sad': isSad,
      'both_checked_in_today': bothCheckedInToday,
      'unlocked_skins': unlockedSkins,
      'water_count': waterCount,
      'last_nourished_at': lastNourishedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory VirtualPetModel.fromMap(Map<String, dynamic> map) {
    return VirtualPetModel(
      id: map['id']?.toString() ?? '',
      pairId: map['pair_id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Blossom',
      petType: PetTypeExtension.fromString(map['pet_type']?.toString() ?? 'heart_plant'),
      skin: map['skin']?.toString() ?? 'default',
      stage: (map['stage'] as num?)?.toInt() ?? 1,
      streakDays: (map['streak_days'] as num?)?.toInt() ?? 0,
      isSad: map['is_sad'] == true,
      bothCheckedInToday: map['both_checked_in_today'] == true,
      unlockedSkins: (map['unlocked_skins'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['default'],
      waterCount: (map['water_count'] as num?)?.toInt() ?? 0,
      lastNourishedAt: map['last_nourished_at'] != null ? DateTime.tryParse(map['last_nourished_at'].toString()) : null,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'].toString()) : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory VirtualPetModel.fromJson(String source) => VirtualPetModel.fromMap(json.decode(source));
}

class PetEventModel {
  final String id;
  final String petId;
  final String pairId;
  final String userId;
  final String eventType; // nourish, name_change, skin_change, stage_up, streak_broken, recovered
  final Map<String, dynamic> details;
  final DateTime createdAt;

  PetEventModel({
    required this.id,
    required this.petId,
    required this.pairId,
    required this.userId,
    required this.eventType,
    this.details = const {},
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pet_id': petId,
      'pair_id': pairId,
      'user_id': userId,
      'event_type': eventType,
      'details': details,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PetEventModel.fromMap(Map<String, dynamic> map) {
    return PetEventModel(
      id: map['id']?.toString() ?? '',
      petId: map['pet_id']?.toString() ?? '',
      pairId: map['pair_id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      eventType: map['event_type']?.toString() ?? 'nourish',
      details: map['details'] is Map<String, dynamic> ? map['details'] : {},
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
