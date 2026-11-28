class GoalModel {
  final String id;
  final String pairId;
  final String title;
  final int targetValue;
  final int currentValue;
  final String unit;
  final bool isCompleted;

  GoalModel({
    required this.id,
    required this.pairId,
    required this.title,
    this.targetValue = 100,
    this.currentValue = 0,
    this.unit = '%',
    this.isCompleted = false,
  });

  double get progress => targetValue > 0 ? (currentValue / targetValue).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'title': title,
    'target_value': targetValue,
    'current_value': currentValue,
    'unit': unit,
    'is_completed': isCompleted,
  };

  factory GoalModel.fromMap(Map<String, dynamic> map) => GoalModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    targetValue: (map['target_value'] as num?)?.toInt() ?? 100,
    currentValue: (map['current_value'] as num?)?.toInt() ?? 0,
    unit: map['unit']?.toString() ?? '%',
    isCompleted: map['is_completed'] == true,
  );
}

class HabitModel {
  final String id;
  final String pairId;
  final String habitName;
  final String emoji;
  final int pairHabitStreak;
  final bool isDoneByMeToday;
  final bool isDoneByPartnerToday;

  HabitModel({
    required this.id,
    required this.pairId,
    required this.habitName,
    this.emoji = '✨',
    this.pairHabitStreak = 0,
    this.isDoneByMeToday = false,
    this.isDoneByPartnerToday = false,
  });

  bool get bothCompletedToday => isDoneByMeToday && isDoneByPartnerToday;

  HabitModel copyWith({
    bool? isDoneByMeToday,
    bool? isDoneByPartnerToday,
    int? pairHabitStreak,
  }) => HabitModel(
    id: id,
    pairId: pairId,
    habitName: habitName,
    emoji: emoji,
    pairHabitStreak: pairHabitStreak ?? this.pairHabitStreak,
    isDoneByMeToday: isDoneByMeToday ?? this.isDoneByMeToday,
    isDoneByPartnerToday: isDoneByPartnerToday ?? this.isDoneByPartnerToday,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'habit_name': habitName,
    'emoji': emoji,
    'pair_habit_streak': pairHabitStreak,
  };

  factory HabitModel.fromMap(Map<String, dynamic> map, {bool meToday = false, bool partnerToday = false}) => HabitModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    habitName: map['habit_name']?.toString() ?? '',
    emoji: map['emoji']?.toString() ?? '✨',
    pairHabitStreak: (map['pair_habit_streak'] as num?)?.toInt() ?? 0,
    isDoneByMeToday: meToday,
    isDoneByPartnerToday: partnerToday,
  );
}

class MoneyGoalModel {
  final String id;
  final String pairId;
  final String title;
  final double targetAmount;
  final double currentAmount;

  MoneyGoalModel({
    required this.id,
    required this.pairId,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
  });

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'title': title,
    'target_amount': targetAmount,
    'current_amount': currentAmount,
  };

  factory MoneyGoalModel.fromMap(Map<String, dynamic> map) => MoneyGoalModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    targetAmount: (map['target_amount'] as num?)?.toDouble() ?? 0.0,
    currentAmount: (map['current_amount'] as num?)?.toDouble() ?? 0.0,
  );
}

class TravelWishlistModel {
  final String id;
  final String pairId;
  final String destination;
  final String? country;
  final String? targetSeason;
  final bool isVisited;

  TravelWishlistModel({
    required this.id,
    required this.pairId,
    required this.destination,
    this.country,
    this.targetSeason,
    this.isVisited = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'destination': destination,
    'country': country,
    'target_season': targetSeason,
    'is_visited': isVisited,
  };

  factory TravelWishlistModel.fromMap(Map<String, dynamic> map) => TravelWishlistModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    destination: map['destination']?.toString() ?? '',
    country: map['country']?.toString(),
    targetSeason: map['target_season']?.toString(),
    isVisited: map['is_visited'] == true,
  );
}
