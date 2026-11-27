import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';

class CelebrationDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final int streakCount;
  final PairType pairType;
  final VoidCallback onShareStreak;
  final VoidCallback onDismiss;

  const CelebrationDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.streakCount,
    required this.pairType,
    required this.onShareStreak,
    required this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required int streakCount,
    required PairType pairType,
    required VoidCallback onShareStreak,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CelebrationDialog(
        title: title,
        subtitle: subtitle,
        streakCount: streakCount,
        pairType: pairType,
        onShareStreak: onShareStreak,
        onDismiss: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  State<CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<CelebrationDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);
    final isLove = widget.pairType == PairType.love;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Confetti Burst
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: isLove
              ? [const Color(0xFFFF3366), const Color(0xFFFF758C), const Color(0xFFFFB8C6), Colors.white]
              : [const Color(0xFF6C5CE7), const Color(0xFF00CEC9), const Color(0xFFFFEAA7), Colors.white],
          numberOfParticles: 35,
          gravity: 0.25,
        ),

        // Dialog Card
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: tokens.cardGradient,
              color: tokens.backgroundDark.withOpacity(0.95),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: tokens.surfaceBorder, width: 2),
              boxShadow: [
                BoxShadow(
                  color: tokens.primary.withOpacity(0.35),
                  blurRadius: 32,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated icon badge
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: tokens.accentGradient,
                    boxShadow: [
                      BoxShadow(
                        color: tokens.primary.withOpacity(0.5),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Icon(
                    isLove ? Icons.favorite_rounded : Icons.star_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),

                // Subtitle
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: tokens.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),

                // Streak Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: tokens.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: tokens.primary.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: tokens.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Day ${widget.streakCount} Streak Secured! 🔥',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Actions
                ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.onDismiss();
                    widget.onShareStreak();
                  },
                  icon: const Icon(Icons.share_rounded, size: 20),
                  label: const Text('Share Streak to Stories'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: widget.onDismiss,
                  child: Text(
                    'Done',
                    style: TextStyle(
                      color: tokens.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
