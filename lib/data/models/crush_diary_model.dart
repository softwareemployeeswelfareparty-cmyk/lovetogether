class CrushEntryModel {
  final String id;
  final String userId;
  final String note;
  final String mood;
  final String? songTitle;
  final String? songArtist;
  final DateTime createdAt;

  CrushEntryModel({
    required this.id,
    required this.userId,
    required this.note,
    required this.mood,
    this.songTitle,
    this.songArtist,
    required this.createdAt,
  });

  factory CrushEntryModel.fromJson(Map<String, dynamic> json) {
    return CrushEntryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      note: json['note'] as String,
      mood: json['mood'] as String? ?? '💭',
      songTitle: json['song_title'] as String?,
      songArtist: json['song_artist'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'note': note,
      'mood': mood,
      if (songTitle != null) 'song_title': songTitle,
      if (songArtist != null) 'song_artist': songArtist,
    };
  }
}

class CourageStepModel {
  final int stepNumber;
  final String title;
  final String description;
  final bool isCompleted;

  const CourageStepModel({
    required this.stepNumber,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  CourageStepModel copyWith({bool? isCompleted}) {
    return CourageStepModel(
      stepNumber: stepNumber,
      title: title,
      description: description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
