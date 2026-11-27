class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctOptionIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    this.correctOptionIndex = 0,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['q'] as String? ?? json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      correctOptionIndex: json['correct'] as int? ?? 0,
    );
  }
}

class QuizAnswerModel {
  final String id;
  final String pairId;
  final String taskId;
  final String userId;
  final int questionIndex;
  final int selectedOption;
  final String? answerText;
  final DateTime answeredAt;

  QuizAnswerModel({
    required this.id,
    required this.pairId,
    required this.taskId,
    required this.userId,
    required this.questionIndex,
    required this.selectedOption,
    this.answerText,
    required this.answeredAt,
  });

  factory QuizAnswerModel.fromJson(Map<String, dynamic> json) {
    return QuizAnswerModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      taskId: json['task_id'] as String,
      userId: json['user_id'] as String,
      questionIndex: json['question_index'] as int,
      selectedOption: json['selected_option'] as int,
      answerText: json['answer_text'] as String?,
      answeredAt: json['answered_at'] != null
          ? DateTime.parse(json['answered_at'] as String)
          : DateTime.now(),
    );
  }
}
