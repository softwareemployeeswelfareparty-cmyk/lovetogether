import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/quiz_question_model.dart';
import '../../data/models/task_challenge_model.dart';

class QuizMiniGameScreen extends StatefulWidget {
  final TaskChallengeModel task;
  final PairType pairType;
  final Function(Map<String, dynamic> answers) onQuizCompleted;

  const QuizMiniGameScreen({
    super.key,
    required this.task,
    required this.pairType,
    required this.onQuizCompleted,
  });

  @override
  State<QuizMiniGameScreen> createState() => _QuizMiniGameScreenState();
}

class _QuizMiniGameScreenState extends State<QuizMiniGameScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  late List<QuizQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _parseQuestions();
  }

  void _parseQuestions() {
    final data = widget.task.contentData;
    if (data.containsKey('questions')) {
      final list = data['questions'] as List<dynamic>;
      _questions = list.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>)).toList();
    } else if (data.containsKey('pairs')) {
      // Would-you-rather
      final list = data['pairs'] as List<dynamic>;
      _questions = list.map((p) {
        return QuizQuestion(
          question: 'Would you rather...?',
          options: [p['a'] as String, p['b'] as String],
        );
      }).toList();
    } else {
      _questions = [
        QuizQuestion(
          question: widget.task.title,
          options: ['Option A', 'Option B', 'Option C', 'Option D'],
        ),
      ];
    }
  }

  void _selectOption(int optionIndex) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedAnswers[_currentQuestionIndex] = optionIndex;
    });
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
    } else {
      // Completed all questions
      final answersFormatted = _selectedAnswers.map((k, v) => MapEntry(k.toString(), v));
      widget.onQuizCompleted(answersFormatted);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);
    final currentQ = _questions[_currentQuestionIndex];
    final selectedOption = _selectedAnswers[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF140816),
      appBar: AppBar(
        title: Text(widget.task.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: tokens.textSecondary),
                  ),
                  Text(
                    '${(((_currentQuestionIndex + 1) / _questions.length) * 100).toInt()}%',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: tokens.primary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _questions.length,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 32),

              // Question Glass Card
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Text(
                  currentQ.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: currentQ.options.length,
                  itemBuilder: (context, idx) {
                    final isSelected = selectedOption == idx;
                    final text = currentQ.options[idx];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: GlassCard(
                        backgroundColor: isSelected
                            ? tokens.primary.withOpacity(0.3)
                            : Colors.white.withOpacity(0.05),
                        borderColor: isSelected ? tokens.primary : Colors.white12,
                        borderWidth: isSelected ? 2.0 : 1.0,
                        padding: const EdgeInsets.all(18),
                        onTap: () => _selectOption(idx),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? tokens.primary : Colors.white10,
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.white24,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  String.fromCharCode(65 + idx), // A, B, C, D
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? Colors.white : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                text,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded, color: tokens.primary, size: 22),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Next / Finish Button
              ElevatedButton(
                onPressed: selectedOption != null ? _next : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: tokens.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(
                  _currentQuestionIndex == _questions.length - 1 ? 'Submit Answers' : 'Next Question',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
