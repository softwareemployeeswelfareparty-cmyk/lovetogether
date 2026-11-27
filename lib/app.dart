import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/app_theme.dart';
import 'config/theme_tokens.dart';
import 'data/repositories/app_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'ui/auth/email_otp_screen.dart';
import 'ui/home/home_screen.dart';
import 'ui/onboarding/animated_welcome_screen.dart';

class LoveApp extends StatefulWidget {
  final AuthRepository authRepo;
  final AppRepository appRepo;

  const LoveApp({
    super.key,
    required this.authRepo,
    required this.appRepo,
  });

  @override
  State<LoveApp> createState() => _LoveAppState();
}

class _LoveAppState extends State<LoveApp> {
  bool _hasSeenOnboarding = false;
  bool _isCheckingOnboarding = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('has_completed_onboarding') ?? false;
    if (mounted) {
      setState(() {
        _hasSeenOnboarding = seen;
        _isCheckingOnboarding = false;
      });
    }
  }

  Future<void> _markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);
    if (mounted) {
      setState(() => _hasSeenOnboarding = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appRepo,
      builder: (context, _) {
        final pairType = widget.appRepo.activePairType;
        final theme = AppTheme.getTheme(AppThemeTokens.of(pairType));

        return MaterialApp(
          title: 'Love & Friends',
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: ListenableBuilder(
            listenable: widget.authRepo,
            builder: (context, _) {
              if (_isCheckingOnboarding) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final status = widget.authRepo.status;

              // 1. Guest Mode -> Directly to HomeScreen with dummy data
              if (status == AuthStatus.guestMode) {
                return HomeScreen(
                  appRepo: widget.appRepo,
                  authRepo: widget.authRepo,
                );
              }

              // 2. Authenticated Real User
              if (status == AuthStatus.authenticated) {
                // If first time new signup, show full onboarding
                if (!_hasSeenOnboarding) {
                  return AnimatedWelcomeScreen(
                    onFinishOnboarding: _markOnboardingComplete,
                  );
                }

                return HomeScreen(
                  appRepo: widget.appRepo,
                  authRepo: widget.authRepo,
                );
              }

              // 3. Unauthenticated -> Email OTP Screen
              return EmailOtpScreen(
                authRepo: widget.authRepo,
                onGuestContinue: () {
                  widget.authRepo.enterGuestMode();
                },
              );
            },
          ),
        );
      },
    );
  }
}
