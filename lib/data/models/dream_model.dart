class DreamStepModel {
  final String id;
  final String dreamId;
  final String pairId;
  final String stepTitle;
  final bool isTicked;
  final String? tickedBy;
  final DateTime? tickedAt;

  DreamStepModel({
    required this.id,
    required this.dreamId,
    required this.pairId,
    required this.stepTitle,
    this.isTicked = false,
    this.tickedBy,
    this.tickedAt,
  });

  DreamStepModel copyWith({bool? isTicked, String? tickedBy, DateTime? tickedAt}) => DreamStepModel(
    id: id,
    dreamId: dreamId,
    pairId: pairId,
    stepTitle: stepTitle,
    isTicked: isTicked ?? this.isTicked,
    tickedBy: tickedBy ?? this.tickedBy,
    tickedAt: tickedAt ?? this.tickedAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'dream_id': dreamId,
    'pair_id': pairId,
    'step_title': stepTitle,
    'is_ticked': isTicked,
    'ticked_by': tickedBy,
    'ticked_at': tickedAt?.toIso8601String(),
  };

  factory DreamStepModel.fromMap(Map<String, dynamic> map) => DreamStepModel(
    id: map['id']?.toString() ?? '',
    dreamId: map['dream_id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    stepTitle: map['step_title']?.toString() ?? '',
    isTicked: map['is_ticked'] == true,
    tickedBy: map['ticked_by']?.toString(),
    tickedAt: map['ticked_at'] != null ? DateTime.tryParse(map['ticked_at'].toString()) : null,
  );
}

class DreamModel {
  final String id;
  final String pairId;
  final String creatorId;
  final String title;
  final String category; // Home, Travel, Career, Family, Wedding, Money, Fitness, Custom
  final String? inspirationImage;
  final DateTime? targetDate;
  final bool isDreamOfMonth;
  final bool isCompleted;
  final List<DreamStepModel> steps;
  final DateTime createdAt;

  DreamModel({
    required this.id,
    required this.pairId,
    required this.creatorId,
    required this.title,
    required this.category,
    this.inspirationImage,
    this.targetDate,
    this.isDreamOfMonth = false,
    this.isCompleted = false,
    this.steps = const [],
    required this.createdAt,
  });

  double get progress {
    if (steps.isEmpty) return isCompleted ? 1.0 : 0.0;
    final ticked = steps.where((s) => s.isTicked).length;
    return ticked / steps.length;
  }

  DreamModel copyWith({
    bool? isCompleted,
    bool? isDreamOfMonth,
    List<DreamStepModel>? steps,
  }) => DreamModel(
    id: id,
    pairId: pairId,
    creatorId: creatorId,
    title: title,
    category: category,
    inspirationImage: inspirationImage,
    targetDate: targetDate,
    isDreamOfMonth: isDreamOfMonth ?? this.isDreamOfMonth,
    isCompleted: isCompleted ?? this.isCompleted,
    steps: steps ?? this.steps,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'creator_id': creatorId,
    'title': title,
    'category': category,
    'inspiration_image': inspirationImage,
    'target_date': targetDate?.toIso8601String().split('T').first,
    'is_dream_of_month': isDreamOfMonth,
    'is_completed': isCompleted,
    'created_at': createdAt.toIso8601String(),
  };

  factory DreamModel.fromMap(Map<String, dynamic> map, [List<DreamStepModel> steps = const []]) => DreamModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    creatorId: map['creator_id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    category: map['category']?.toString() ?? 'Custom',
    inspirationImage: map['inspiration_image']?.toString(),
    targetDate: map['target_date'] != null ? DateTime.tryParse(map['target_date'].toString()) : null,
    isDreamOfMonth: map['is_dream_of_month'] == true,
    isCompleted: map['is_completed'] == true,
    steps: steps,
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}
