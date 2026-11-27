import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/task_challenge_model.dart';
import '../../data/repositories/app_repository.dart';
import 'task_detail_screen.dart';

class ChallengeCalendarView extends StatefulWidget {
  final AppRepository appRepo;

  const ChallengeCalendarView({super.key, required this.appRepo});

  @override
  State<ChallengeCalendarView> createState() => _ChallengeCalendarViewState();
}

class _ChallengeCalendarViewState extends State<ChallengeCalendarView> {
  List<TaskChallengeModel> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final activePair = widget.appRepo.activePairSpace;
    final currentStreak = activePair?.currentStreak ?? 0;
    // Current day corresponds to current streak + 1
    final currentDay = (currentStreak + 1).clamp(1, 30);

    final tasks = await widget.appRepo.getTasksForActivePair(currentDay);
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    }
  }

  IconData _getCategoryIcon(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.question:
        return Icons.chat_bubble_outline_rounded;
      case TaskCategory.miniGame:
        return Icons.sports_esports_rounded;
      case TaskCategory.quiz:
        return Icons.quiz_rounded;
      case TaskCategory.activity:
        return Icons.handshake_rounded;
      case TaskCategory.learningCard:
        return Icons.lightbulb_outline_rounded;
    }
  }

  String _getCategoryLabel(TaskCategory cat) {
    switch (cat) {
      case TaskCategory.question:
        return 'Question';
      case TaskCategory.miniGame:
        return 'Mini Game';
      case TaskCategory.quiz:
        return 'Quiz';
      case TaskCategory.activity:
        return 'Activity';
      case TaskCategory.learningCard:
        return 'Insight';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final activePair = widget.appRepo.activePairSpace;
    final currentStreak = activePair?.currentStreak ?? 0;
    final currentActiveDay = (currentStreak + 1).clamp(1, 30);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: tokens.primary))
          : CustomScrollView(
              slivers: [
                // Header with Progress
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tokens.pairType == PairType.love
                                        ? '30-Day Couple Journey'
                                        : '30-Day Bestie Challenge',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Day $currentActiveDay of 30',
                                    style: TextStyle(fontSize: 14, color: tokens.textSecondary),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: tokens.accentGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${((currentStreak / 30) * 100).toInt()}% Done',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: (currentStreak / 30).clamp(0.0, 1.0),
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Days List
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final task = _tasks[index];
                        final isCompleted = task.isBothCompleted;
                        final isToday = task.dayNumber == currentActiveDay;
                        final isLocked = task.dayNumber > currentActiveDay;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            backgroundColor: isToday
                                ? tokens.primary.withOpacity(0.2)
                                : (isCompleted ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.03)),
                            borderColor: isToday
                                ? tokens.primary
                                : (isCompleted ? tokens.primary.withOpacity(0.4) : Colors.white10),
                            borderWidth: isToday ? 2.0 : 1.0,
                            padding: const EdgeInsets.all(16),
                            onTap: isLocked
                                ? () {
                                    HapticFeedback.lightImpact();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Day ${task.dayNumber} unlocks once previous days are completed!'),
                                      ),
                                    );
                                  }
                                : () async {
                                    HapticFeedback.lightImpact();
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => TaskDetailScreen(
                                          task: task,
                                          appRepo: widget.appRepo,
                                        ),
                                      ),
                                    );
                                    _loadTasks();
                                  },
                            child: Row(
                              children: [
                                // Day Badge
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isCompleted
                                        ? tokens.primary
                                        : (isToday ? tokens.primary.withOpacity(0.3) : Colors.white10),
                                  ),
                                  child: Center(
                                    child: isCompleted
                                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 24)
                                        : (isLocked
                                            ? const Icon(Icons.lock_outline_rounded, color: Colors.white38, size: 20)
                                            : Text(
                                                '${task.dayNumber}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                ),
                                              )),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Title & Category
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            _getCategoryIcon(task.category),
                                            size: 14,
                                            color: isToday ? tokens.accent : tokens.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _getCategoryLabel(task.category).toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isToday ? tokens.accent : tokens.textSecondary,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          if (isToday) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: tokens.primary,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'TODAY',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        task.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: isLocked ? Colors.white38 : Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white38),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: _tasks.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
