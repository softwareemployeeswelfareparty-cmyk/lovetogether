import '../../config/theme_tokens.dart';

enum TaskCategory { question, miniGame, quiz, activity, learningCard }

class TaskChallengeModel {
  final String id;
  final int dayNumber;
  final PairType type;
  final TaskCategory category;
  final String title;
  final String description;
  final Map<String, dynamic> contentData;
  final bool isCompletedByMe;
  final bool isCompletedByPartner;

  TaskChallengeModel({
    required this.id,
    required this.dayNumber,
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    required this.contentData,
    this.isCompletedByMe = false,
    this.isCompletedByPartner = false,
  });

  bool get isBothCompleted => isCompletedByMe && isCompletedByPartner;

  factory TaskChallengeModel.fromJson(
    Map<String, dynamic> json, {
    bool isCompletedByMe = false,
    bool isCompletedByPartner = false,
  }) {
    return TaskChallengeModel(
      id: json['id'] as String,
      dayNumber: json['day_number'] as int,
      type: (json['type'] as String?) == 'friend' ? PairType.friend : PairType.love,
      category: _parseCategory(json['category'] as String?),
      title: json['title'] as String,
      description: json['description'] as String,
      contentData: json['content_data'] as Map<String, dynamic>? ?? {},
      isCompletedByMe: isCompletedByMe,
      isCompletedByPartner: isCompletedByPartner,
    );
  }

  static TaskCategory _parseCategory(String? category) {
    switch (category) {
      case 'question':
        return TaskCategory.question;
      case 'mini_game':
        return TaskCategory.miniGame;
      case 'quiz':
        return TaskCategory.quiz;
      case 'activity':
        return TaskCategory.activity;
      case 'learning_card':
        return TaskCategory.learningCard;
      default:
        return TaskCategory.question;
    }
  }

  TaskChallengeModel copyWith({
    bool? isCompletedByMe,
    bool? isCompletedByPartner,
  }) {
    return TaskChallengeModel(
      id: id,
      dayNumber: dayNumber,
      type: type,
      category: category,
      title: title,
      description: description,
      contentData: contentData,
      isCompletedByMe: isCompletedByMe ?? this.isCompletedByMe,
      isCompletedByPartner: isCompletedByPartner ?? this.isCompletedByPartner,
    );
  }
}
