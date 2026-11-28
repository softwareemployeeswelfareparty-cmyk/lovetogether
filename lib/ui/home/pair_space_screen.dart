import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/streak_counter.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/repositories/app_repository.dart';
import '../tasks/task_detail_screen.dart';
import 'pair_switcher_sheet.dart';
import '../checkin/daily_checkin_screen.dart';
import '../games/games_hub_screen.dart';
import '../plans/shared_plans_screen.dart';
import '../safety/safe_status_screen.dart';
import '../crush/crush_diary_screen.dart';
import '../pet/virtual_pet_screen.dart';
import '../focus/focus_together_screen.dart';
import '../lists/shared_lists_screen.dart';
import '../cards/appreciation_cards_screen.dart';
import '../gifts/virtual_gifts_screen.dart';
import '../gifts/open_when_letters_screen.dart';
import '../timeline/story_timeline_screen.dart';
import '../dreams/vision_board_screen.dart';
import '../goals/shared_goals_habits_screen.dart';
import '../motivation/motivation_screen.dart';
import '../monetization/premium_screen.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../connections/connection_requests_screen.dart';
import '../../core/utils/id_generator.dart';
import 'package:share_plus/share_plus.dart';

class PairSpaceScreen extends StatefulWidget {
  final AppRepository appRepo;
  final VoidCallback onOpenChallenges;
  final VoidCallback onOpenThoughts;
  final VoidCallback onOpenMusic;

  const PairSpaceScreen({
    super.key,
    required this.appRepo,
    required this.onOpenChallenges,
    required this.onOpenThoughts,
    required this.onOpenMusic,
  });

  @override
  State<PairSpaceScreen> createState() => _PairSpaceScreenState();
}

class _PairSpaceScreenState extends State<PairSpaceScreen> {
  bool _isPingActive = false;

  void _sendSilentPing(PairType type) {
    HapticFeedback.heavyImpact();
    setState(() => _isPingActive = true);
    final isLove = type == PairType.love;
    widget.appRepo.sendSilentPing(isLove);

    final String msg;
    if (type == PairType.love) {
      msg = '❤️ Sent silent heart to your partner!';
    } else if (type == PairType.crush) {
      msg = '✨ Sent secret sparkle to your crush!';
    } else {
      msg = '⭐ Sent silent star to your bestie!';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppThemeTokens.of(type).primary,
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _isPingActive = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final activePair = widget.appRepo.activePairSpace;
    final partner = activePair?.partner;
    final isLove = widget.appRepo.activePairType == PairType.love;
    final streak = activePair?.currentStreak ?? 0;
    final bestStreak = activePair?.bestStreak ?? 0;
    final isAtRisk = activePair?.isAtRisk ?? false;
    final currentDay = (streak + 1).clamp(1, 30);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar: Partner Identity & Switcher
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => PairSwitcherSheet.show(context, appRepo: widget.appRepo),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: tokens.primary.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: tokens.primary.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tokens.themeIcon, color: tokens.primary, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            partner?.displayName ?? (widget.appRepo.isTamil ? 'இணைப்பு இல்லை (+)' : 'No Partner Yet (+)'),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 18),
                        ],
                      ),
                    ),
                  ),

                  // Premium Button & Streak Counter
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PremiumSubscriptionScreen(pairType: widget.appRepo.activePairType),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.amber.withOpacity(0.4)),
                          ),
                          child: const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                        ),
                      ),
                      StreakCounterWidget(
                        currentStreak: streak,
                        bestStreak: bestStreak,
                        isAtRisk: isAtRisk,
                        pairType: widget.appRepo.activePairType,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Connect Partner Prominent Card (Shown when not connected yet)
              if (activePair == null || activePair.partner.handle == '@connect' || activePair.id == 'empty') ...[
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  backgroundColor: tokens.primary.withOpacity(0.25),
                  borderColor: tokens.primary.withOpacity(0.5),
                  borderWidth: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: tokens.accentGradient,
                            ),
                            child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.appRepo.isTamil ? 'பார்ட்னரை இணைக்கவும்' : 'Connect Your Partner',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.appRepo.isTamil
                                      ? 'இருவரும் இணைந்து Tasks, Pet, Songs ஒன்றாகக் கேட்க இந்த இணைப்பை பகிரவும்!'
                                      : 'Connect to grow your virtual pet, complete daily tasks & sync music together!',
                                  style: TextStyle(fontSize: 12, color: tokens.textSecondary, height: 1.3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.share_rounded, size: 16),
                              label: Text(widget.appRepo.isTamil ? 'WhatsApp அழைப்பு' : 'WhatsApp Invite'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF25D366),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () {
                                final myHandle = widget.appRepo.currentUserProfile?.handle ?? '@user';
                                final link = IdGenerator.buildInviteLink(myHandle);
                                final msg = widget.appRepo.isTamil
                                    ? 'ஹாய்! Love & Friends ஆப்பில் என்னுடன் இணைந்து நமது விர்ச்சுவல் செடியை வளர்க்கவும், பாடல்களை ஒன்றாகக் கேட்கவும் இந்த லிங்கைத் திறக்கவும்: $link'
                                    : 'Hey! Join me on Love & Friends to grow our shared pet, complete daily tasks and listen to music together: $link';
                                Share.share(msg);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.person_add_rounded, size: 16),
                              label: Text(widget.appRepo.isTamil ? 'ID உள்ளிட' : 'Enter Handle'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white38),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ConnectionRequestsScreen(appRepo: widget.appRepo),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 3D Tilt Today's Challenge Highlight Card
              TiltCard3D(
                onTap: widget.onOpenChallenges,
                child: GlassCard(
                  padding: const EdgeInsets.all(24),
                  backgroundColor: tokens.primary.withOpacity(0.2),
                  borderColor: tokens.primary.withOpacity(0.4),
                  borderWidth: 1.5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: tokens.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'DAY $currentDay OF 30',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                          ),
                          if (isAtRisk)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'STREAK AT RISK 🔥',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black87),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isLove ? 'Deepen Your Connection Today' : 'Bestie Adventure of the Day',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Complete today\'s challenge together before midnight to secure your streak.',
                        style: TextStyle(fontSize: 14, color: tokens.textSecondary, height: 1.35),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Text(
                            'Open Today\'s Challenge',
                            style: TextStyle(fontWeight: FontWeight.w700, color: tokens.accent, fontSize: 14),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, color: tokens.accent, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Silent Ping Button ("Thinking of you")
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _sendSilentPing(widget.appRepo.activePairType),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 300),
                        scale: _isPingActive ? 1.3 : 1.0,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: tokens.accentGradient,
                            boxShadow: [
                              BoxShadow(color: tokens.primary.withOpacity(0.5), blurRadius: 16),
                            ],
                          ),
                          child: Icon(
                            isLove ? Icons.favorite_rounded : Icons.star_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Silent Ping',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to let them know they are in your mind right now.',
                            style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Grid Shortcuts: Daily Thought & Listen Together
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: widget.onOpenThoughts,
                      child: GlassCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: tokens.primary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.lock_rounded, color: tokens.primary, size: 20),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Daily Thought',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Private & mystery locked',
                              style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TiltCard3D(
                      onTap: widget.onOpenMusic,
                      child: GlassCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: tokens.secondary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.headphones_rounded, color: tokens.secondary, size: 20),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Listen Together',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Synced in real-time',
                              style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Row 2: Daily Check-in & Games Hub
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DailyCheckinScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: tokens.primary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                widget.appRepo.activePairType == PairType.crush ? '✨' : '🥰',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Check-in', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Mood sync', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GamesHubScreen(initialType: widget.appRepo.activePairType),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: tokens.secondary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🎲', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Games Hub', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('FLAMES & Quizzes', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 3: Shared Plans & Safe Status (or Crush Diary)
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        if (widget.appRepo.activePairType == PairType.crush) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CrushDiaryScreen(),
                            ),
                          );
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SharedPlansScreen(appRepo: widget.appRepo),
                            ),
                          );
                        }
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00CEC9).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                widget.appRepo.activePairType == PairType.crush
                                    ? Icons.auto_stories_rounded
                                    : Icons.calendar_month_rounded,
                                color: const Color(0xFF00CEC9),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.appRepo.activePairType == PairType.crush
                                        ? 'Crush Diary'
                                        : 'Shared Plans',
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14),
                                  ),
                                  Text(
                                    widget.appRepo.activePairType == PairType.crush
                                        ? 'Secret moments'
                                        : 'Calendar & meetup',
                                    style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SafeStatusScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.shield_outlined, color: Colors.greenAccent, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Safe Status', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Leaving / Reached', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 4: Virtual Pet/Plant & Focus Together (Pomodoro)
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => VirtualPetScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2ECC71).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🌱', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Virtual Plant', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Check-in to grow', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => FocusTogetherScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE67E22).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('⏱️', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Focus Together', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Synced Pomodoro', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 5: Shared Lists & Expense Splitter & Appreciation Cards
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SharedListsScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3498DB).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF3498DB), size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Lists & Split', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Checklist & 50/50', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AppreciationCardsScreen(
                              pairType: widget.appRepo.activePairType,
                              partnerName: partner?.displayName,
                            ),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF758C).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('💌', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Love Cards', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Thanks & Sorry', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 6: Virtual Gifts & Coins & Open When Letters
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => VirtualGiftsScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.purpleAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🎁', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Gifts & Coins', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Surprises & Treats', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OpenWhenLettersScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.pinkAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('💌', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Open When...', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Comfort letters', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 7: Story Timeline & Vision Board (Dreams)
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StoryTimelineScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.indigoAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('📖', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Our Story', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Meetups & Timeline', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => VisionBoardScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.tealAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🌌', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Vision Board', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Shared Dreams', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Row 8: Habits & Funds & Motivation & Wins
              Row(
                children: [
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SharedGoalsHabitsScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.amberAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🎯', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Habits & Funds', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Streaks & Travel', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TiltCard3D(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MotivationScreen(appRepo: widget.appRepo),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.deepOrangeAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('🏆', style: TextStyle(fontSize: 18)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Motivation', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                                  Text('Wins & Big Days', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bottom Adaptive Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'pair_space'),
            ],
          ),
        ),
      ),
    );
  }
}
