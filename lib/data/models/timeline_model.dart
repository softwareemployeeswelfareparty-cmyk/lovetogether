class MeetupModel {
  final String id;
  final String pairId;
  final String creatorId;
  final DateTime meetDate;
  final String locationNote;
  final String? note;
  final String? mood;
  final DateTime createdAt;

  MeetupModel({
    required this.id,
    required this.pairId,
    required this.creatorId,
    required this.meetDate,
    required this.locationNote,
    this.note,
    this.mood,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'creator_id': creatorId,
    'meet_date': meetDate.toIso8601String().split('T').first,
    'location_note': locationNote,
    'note': note,
    'mood': mood,
    'created_at': createdAt.toIso8601String(),
  };

  factory MeetupModel.fromMap(Map<String, dynamic> map) => MeetupModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    creatorId: map['creator_id']?.toString() ?? '',
    meetDate: DateTime.tryParse(map['meet_date']?.toString() ?? '') ?? DateTime.now(),
    locationNote: map['location_note']?.toString() ?? 'Together',
    note: map['note']?.toString(),
    mood: map['mood']?.toString(),
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class StoryMilestoneModel {
  final String id;
  final String pairId;
  final String title;
  final DateTime milestoneDate;
  final String category; // first_meet, first_date, anniversary, streak_milestone, meetup, gift, custom
  final String? description;
  final String emoji;
  final DateTime createdAt;

  StoryMilestoneModel({
    required this.id,
    required this.pairId,
    required this.title,
    required this.milestoneDate,
    required this.category,
    this.description,
    this.emoji = '✨',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'title': title,
    'milestone_date': milestoneDate.toIso8601String().split('T').first,
    'category': category,
    'description': description,
    'emoji': emoji,
    'created_at': createdAt.toIso8601String(),
  };

  factory StoryMilestoneModel.fromMap(Map<String, dynamic> map) => StoryMilestoneModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    milestoneDate: DateTime.tryParse(map['milestone_date']?.toString() ?? '') ?? DateTime.now(),
    category: map['category']?.toString() ?? 'custom',
    description: map['description']?.toString(),
    emoji: map['emoji']?.toString() ?? '✨',
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}

class MemoryBookModel {
  final String id;
  final String pairId;
  final int year;
  final String title;
  final int totalMeetups;
  final int bestStreak;
  final List<String> highlights;
  final String? pdfUrl;
  final DateTime createdAt;

  MemoryBookModel({
    required this.id,
    required this.pairId,
    required this.year,
    required this.title,
    required this.totalMeetups,
    required this.bestStreak,
    this.highlights = const [],
    this.pdfUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pair_id': pairId,
    'year': year,
    'title': title,
    'total_meetups': totalMeetups,
    'best_streak': bestStreak,
    'highlights': highlights,
    'pdf_url': pdfUrl,
    'created_at': createdAt.toIso8601String(),
  };

  factory MemoryBookModel.fromMap(Map<String, dynamic> map) => MemoryBookModel(
    id: map['id']?.toString() ?? '',
    pairId: map['pair_id']?.toString() ?? '',
    year: (map['year'] as num?)?.toInt() ?? DateTime.now().year,
    title: map['title']?.toString() ?? 'Annual Memory Book',
    totalMeetups: (map['total_meetups'] as num?)?.toInt() ?? 0,
    bestStreak: (map['best_streak'] as num?)?.toInt() ?? 0,
    highlights: (map['highlights'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    pdfUrl: map['pdf_url']?.toString(),
    createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
  );
}
