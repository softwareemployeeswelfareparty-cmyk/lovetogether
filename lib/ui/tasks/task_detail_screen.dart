import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/utils/share_card_generator.dart';
import '../../core/widgets/celebration_dialog.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/task_challenge_model.dart';
import '../../data/repositories/app_repository.dart';
import 'quiz_mini_game_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskChallengeModel task;
  final AppRepository appRepo;

  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.appRepo,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _responseController = TextEditingController();
  final GlobalKey _shareCardKey = GlobalKey();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _completeTask([Map<String, dynamic>? extraData]) async {
    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    final response = extraData ?? {
      'text': _responseController.text.trim(),
    };

    await widget.appRepo.completeTask(
      taskId: widget.task.id,
      dayNumber: widget.task.dayNumber,
      responseData: response,
    );

    setState(() => _isSubmitting = false);

    if (mounted) {
      final pair = widget.appRepo.activePairSpace;
      final streak = pair?.currentStreak ?? 1;

      // Show Celebration Dialog
      await CelebrationDialog.show(
        context,
        title: 'Task Completed! 🎉',
        subtitle: 'Both you and your partner completed today\'s activity. Your streak has been safely secured!',
        streakCount: streak,
        pairType: widget.task.type,
        onShareStreak: _openShareSheet,
      );
    }
  }

  void _openShareSheet() {
    final pair = widget.appRepo.activePairSpace;
    final handle = widget.appRepo.currentUserProfile?.handle ?? '@love_user';
    final streak = pair?.currentStreak ?? 1;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF140816),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Share Your Streak Story',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Story image is ready to post on Instagram Stories or WhatsApp Status. Private answers are never included.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.white60),
              ),
              const SizedBox(height: 20),

              // Off-screen preview / render boundary
              SizedBox(
                height: 380,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: RepaintBoundary(
                    key: _shareCardKey,
                    child: ShareCardGenerator.buildStoryCard(
                      taskTitle: widget.task.title,
                      dayNumber: widget.task.dayNumber,
                      streakCount: streak,
                      userHandle: handle,
                      pairType: widget.task.type,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  Navigator.of(ctx).pop();
                  await ShareCardGenerator.captureAndShare(
                    boundaryKey: _shareCardKey,
                    taskTitle: widget.task.title,
                    dayNumber: widget.task.dayNumber,
                    streakCount: streak,
                    handle: handle,
                    pairType: widget.task.type,
                  );
                },
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share to Instagram / WhatsApp'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.task.type == PairType.love
                      ? const Color(0xFFFF3366)
                      : const Color(0xFF6C5CE7),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.task.type);
    final isQuiz = widget.task.category == TaskCategory.quiz || widget.task.category == TaskCategory.miniGame;
    final isBothCompleted = widget.task.isBothCompleted;

    return Scaffold(
      backgroundColor: const Color(0xFF140816),
      appBar: AppBar(
        title: Text('Day ${widget.task.dayNumber}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Task Category Badge & Title Card
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tokens.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.task.category.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: tokens.accent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.task.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.task.description,
                    style: TextStyle(
                      fontSize: 15,
                      color: tokens.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Category Specific Body
            if (widget.task.category == TaskCategory.learningCard) ...[
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_rounded, color: tokens.accent, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          widget.task.contentData['title'] ?? 'Insight',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.task.contentData['body'] ?? '',
                      style: TextStyle(fontSize: 14, color: tokens.textSecondary, height: 1.45),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tokens.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '💡 Action: ${widget.task.contentData['action'] ?? ''}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // If Question or Activity: reflection text field
            if (!isQuiz) ...[
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Private Response',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'This will only be revealed once your partner also completes today\'s task.',
                      style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _responseController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Write your thoughts or answer here...',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.25),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],

            // Action Button
            if (isBothCompleted) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.check_circle_rounded, color: Colors.greenAccent),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Completed by both partners! Today\'s streak is secured.',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _openShareSheet,
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share Streak Card'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: tokens.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ] else if (isQuiz) ...[
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => QuizMiniGameScreen(
                        task: widget.task,
                        pairType: widget.task.type,
                        onQuizCompleted: (answers) => _completeTask(answers),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start Interactive Quiz / Game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: tokens.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ] else ...[
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _completeTask(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: tokens.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isSubmitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                    : const Text('Complete Today\'s Task', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
