enum PetType { plant, cat, dog }

class VirtualPetModel {
  final String id;
  final String pairId;
  final PetType petType;
  final String name;
  final int stage; // 1 to 4
  final int streakDays;
  final int waterCount;
  final bool isThirsty;
  final DateTime lastNourishedAt;

  VirtualPetModel({
    required this.id,
    required this.pairId,
    this.petType = PetType.plant,
    required this.name,
    this.stage = 1,
    this.streakDays = 1,
    this.waterCount = 0,
    this.isThirsty = false,
    required this.lastNourishedAt,
  });

  String get stageEmoji {
    if (isThirsty) {
      switch (petType) {
        case PetType.plant:
          return '🥀';
        case PetType.cat:
          return '😿';
        case PetType.dog:
          return '🥺';
      }
    }
    switch (petType) {
      case PetType.plant:
        if (stage == 1) return '🌱';
        if (stage == 2) return '🌿';
        if (stage == 3) return '🌸';
        return '🌳';
      case PetType.cat:
        if (stage == 1) return '🐱';
        if (stage == 2) return '😺';
        if (stage == 3) return '😻';
        return '🦁';
      case PetType.dog:
        if (stage == 1) return '🐶';
        if (stage == 2) return '🐕';
        if (stage == 3) return '🦮';
        return '🐕‍🦺';
    }
  }

  String get stageLabel {
    if (stage == 1) return 'Sprout (முளை)';
    if (stage == 2) return 'Growing (வளரும் பருவம்)';
    if (stage == 3) return 'Blooming (பூக்கும் பருவம்)';
    return 'Majestic Bloom (முழு வளர்ச்சி)';
  }

  VirtualPetModel copyWith({
    int? stage,
    int? streakDays,
    int? waterCount,
    bool? isThirsty,
    DateTime? lastNourishedAt,
  }) {
    return VirtualPetModel(
      id: id,
      pairId: pairId,
      petType: petType,
      name: name,
      stage: stage ?? this.stage,
      streakDays: streakDays ?? this.streakDays,
      waterCount: waterCount ?? this.waterCount,
      isThirsty: isThirsty ?? this.isThirsty,
      lastNourishedAt: lastNourishedAt ?? this.lastNourishedAt,
    );
  }
}
