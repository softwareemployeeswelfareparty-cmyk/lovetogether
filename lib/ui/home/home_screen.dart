import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../data/repositories/app_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../music/listen_together_view.dart';
import '../profile/profile_screen.dart';
import '../tasks/challenge_calendar_view.dart';
import '../thoughts/daily_thought_screen.dart';
import 'guest_banner.dart';
import 'pair_space_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppRepository appRepo;
  final AuthRepository authRepo;

  const HomeScreen({
    super.key,
    required this.appRepo,
    required this.authRepo,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  StreamSubscription? _pingSub;

  @override
  void initState() {
    super.initState();
    _listenToPings();
  }

  void _listenToPings() {
    final stream = widget.appRepo.streamSilentPings();
    _pingSub = stream?.listen((msg) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: widget.appRepo.activePairType == PairType.love
              ? const Color(0xFFFF3366)
              : const Color(0xFF6C5CE7),
          duration: const Duration(seconds: 3),
        ),
      );
    });
  }

  @override
  void dispose() {
    _pingSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appRepo,
      builder: (context, _) {
        final pairType = widget.appRepo.activePairType;
        final tokens = AppThemeTokens.of(pairType);

        final screens = [
          PairSpaceScreen(
            appRepo: widget.appRepo,
            onOpenChallenges: () => setState(() => _currentIndex = 1),
            onOpenThoughts: () => setState(() => _currentIndex = 2),
            onOpenMusic: () => setState(() => _currentIndex = 3),
          ),
          ChallengeCalendarView(appRepo: widget.appRepo),
          DailyThoughtScreen(appRepo: widget.appRepo),
          ListenTogetherView(appRepo: widget.appRepo),
          ProfileScreen(appRepo: widget.appRepo),
        ];

        return Scaffold(
          body: AnimatedMeshGradientBackground(
            pairType: pairType,
            child: Column(
              children: [
                // Guest Banner if applicable
                if (widget.appRepo.isGuest)
                  GuestBanner(
                    onSignUpTapped: () {
                      GuestBanner.showSignUpPrompt(context, onSignUp: () {
                        widget.authRepo.signOut();
                      });
                    },
                  ),

                Expanded(
                  child: screens[_currentIndex],
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: tokens.backgroundDark.withOpacity(0.92),
              border: Border(top: BorderSide(color: tokens.surfaceBorder)),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (idx) {
                HapticFeedback.selectionClick();
                setState(() => _currentIndex = idx);
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: tokens.primary,
              unselectedItemColor: Colors.white54,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(tokens.themeIcon),
                  label: 'Space',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_rounded),
                  label: '30 Days',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.lock_rounded),
                  label: 'Thought',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.headphones_rounded),
                  label: 'Music',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
