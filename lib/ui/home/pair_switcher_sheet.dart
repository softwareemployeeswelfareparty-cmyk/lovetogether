import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/pair_space_model.dart';
import '../../data/repositories/app_repository.dart';
import '../connections/connection_requests_screen.dart';

class PairSwitcherSheet extends StatelessWidget {
  final AppRepository appRepo;

  const PairSwitcherSheet({super.key, required this.appRepo});

  static void show(BuildContext context, {required AppRepository appRepo}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => PairSwitcherSheet(appRepo: appRepo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spaces = appRepo.pairSpaces;
    final activeId = appRepo.activePairId;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF140816),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Colors.white24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Connected Spaces',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (appRepo.pendingRequests.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${appRepo.pendingRequests.length} pending',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Love, Friend, and Crush spaces are strictly isolated.',
            style: TextStyle(fontSize: 13, color: Colors.white60),
          ),
          const SizedBox(height: 20),

          // List of Spaces
          if (spaces.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No connected spaces yet.\nSend an invite to get started!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), height: 1.4),
                ),
              ),
            ),
          ] else ...[
            ...spaces.map((space) {
              final isLove = space.type == PairType.love;
              final isSelected = space.id == activeId;
              final tokens = AppThemeTokens.of(space.type);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  backgroundColor: isSelected ? tokens.primary.withOpacity(0.25) : Colors.white.withOpacity(0.04),
                  borderColor: isSelected ? tokens.primary : Colors.white12,
                  borderWidth: isSelected ? 2.0 : 1.0,
                  padding: const EdgeInsets.all(16),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    appRepo.setActivePair(space.id);
                    Navigator.of(context).pop();
                  },
                  child: Row(
                    children: [
                      // Space Icon
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: tokens.accentGradient,
                        ),
                        child: Icon(
                          isLove ? Icons.favorite_rounded : Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Partner Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  space.partner.displayName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: tokens.primary.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isLove ? 'LOVE' : 'FRIEND',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: tokens.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              space.partner.handle,
                              style: TextStyle(fontSize: 13, color: tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),

                      // Streak Counter Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: tokens.primary,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${space.currentStreak}d',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.check_circle_rounded, color: tokens.primary, size: 22),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
          const SizedBox(height: 16),

          // Add / Manage Connections Button
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConnectionRequestsScreen(appRepo: appRepo),
                ),
              );
            },
            icon: const Icon(Icons.person_add_rounded, size: 20),
            label: const Text('Manage & Add Connections'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
