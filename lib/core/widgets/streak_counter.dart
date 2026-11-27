import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';

class StreakCounterWidget extends StatefulWidget {
  final int currentStreak;
  final int bestStreak;
  final bool isAtRisk;
  final PairType pairType;

  const StreakCounterWidget({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
    required this.isAtRisk,
    required this.pairType,
  });

  @override
  State<StreakCounterWidget> createState() => _StreakCounterWidgetState();
}

class _StreakCounterWidgetState extends State<StreakCounterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isAtRisk || widget.currentStreak > 0) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant StreakCounterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAtRisk != oldWidget.isAtRisk) {
      if (widget.isAtRisk) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);
    final isLove = widget.pairType == PairType.love;

    return GestureDetector(
      onTap: _onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: widget.isAtRisk
              ? Colors.amber.withOpacity(0.2)
              : tokens.primary.withOpacity(0.18),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: widget.isAtRisk
                ? Colors.amber.withOpacity(0.6)
                : tokens.primary.withOpacity(0.4),
            width: 1.5,
          ),
          boxShadow: [
            if (widget.isAtRisk)
              BoxShadow(
                color: Colors.amber.withOpacity(0.3),
                blurRadius: 16,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: tokens.primary.withOpacity(0.2),
                blurRadius: 12,
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Icon(
                widget.isAtRisk
                    ? Icons.warning_amber_rounded
                    : (isLove ? Icons.local_fire_department_rounded : Icons.bolt_rounded),
                color: widget.isAtRisk ? Colors.amberAccent : tokens.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${widget.currentStreak} Days',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
                letterSpacing: 0.3,
              ),
            ),
            if (widget.bestStreak > 0) ...[
              const SizedBox(width: 8),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.textSecondary.withOpacity(0.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Best: ${widget.bestStreak}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: tokens.textSecondary,
                ),
              ),
            ],
            if (widget.isAtRisk) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'AT RISK',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
