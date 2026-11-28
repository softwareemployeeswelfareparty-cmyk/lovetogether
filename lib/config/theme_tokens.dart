import 'package:flutter/material.dart';

enum PairType { love, friend, crush }

class AppThemeTokens {
  final PairType pairType;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color backgroundDark;
  final Color backgroundLight;
  final Color surfaceGlass;
  final Color surfaceBorder;
  final Color textPrimary;
  final Color textSecondary;
  final LinearGradient backgroundGradient;
  final LinearGradient cardGradient;
  final LinearGradient accentGradient;
  final IconData themeIcon;
  final String themeLabel;

  const AppThemeTokens({
    required this.pairType,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.backgroundDark,
    required this.backgroundLight,
    required this.surfaceGlass,
    required this.surfaceBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.backgroundGradient,
    required this.cardGradient,
    required this.accentGradient,
    required this.themeIcon,
    required this.themeLabel,
  });

  // Love Theme: Romantic, soft pinks/reds, floating hearts, warm sunset vibes
  static const AppThemeTokens love = AppThemeTokens(
    pairType: PairType.love,
    primary: Color(0xFFFF3366),
    secondary: Color(0xFFFF6584),
    accent: Color(0xFFFFB8C6),
    backgroundDark: Color(0xFF1A0A16),
    backgroundLight: Color(0xFFFFF0F3),
    surfaceGlass: Color(0x33FF3366),
    surfaceBorder: Color(0x44FF6584),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFF9D2E0),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF1E071A), Color(0xFF2C0924), Color(0xFF0F040E)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0x38FF3366), Color(0x18FF6584)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFFF3366), Color(0xFFFF758C)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    themeIcon: Icons.favorite_rounded,
    themeLabel: 'Love Space',
  );

  // Friend Theme: Vibrant playful colors, stars, confetti, bright bestie vibes
  static const AppThemeTokens friend = AppThemeTokens(
    pairType: PairType.friend,
    primary: Color(0xFF6C5CE7),
    secondary: Color(0xFF00CEC9),
    accent: Color(0xFFFFEAA7),
    backgroundDark: Color(0xFF0B0E26),
    backgroundLight: Color(0xFFF0F4FF),
    surfaceGlass: Color(0x336C5CE7),
    surfaceBorder: Color(0x4400CEC9),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFD2D8F9),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF0F1235), Color(0xFF181C4F), Color(0xFF08091C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0x386C5CE7), Color(0x1800CEC9)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    themeIcon: Icons.auto_awesome_rounded,
    themeLabel: 'Friend Space',
  );

  // Crush Theme: Soft, private, dreamy, delicate purple/violet twilight vibes
  static const AppThemeTokens crush = AppThemeTokens(
    pairType: PairType.crush,
    primary: Color(0xFFA29BFE),
    secondary: Color(0xFFE056FD),
    accent: Color(0xFFFFD1DC),
    backgroundDark: Color(0xFF130E24),
    backgroundLight: Color(0xFFF7F5FC),
    surfaceGlass: Color(0x33A29BFE),
    surfaceBorder: Color(0x44E056FD),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFE5DEFF),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF1A1230), Color(0xFF271745), Color(0xFF0F091C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0x38A29BFE), Color(0x18E056FD)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    accentGradient: LinearGradient(
      colors: [Color(0xFFA29BFE), Color(0xFFE056FD)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    themeIcon: Icons.auto_awesome_rounded,
    themeLabel: 'Crush Space',
  );

  static AppThemeTokens of(PairType type) {
    switch (type) {
      case PairType.love:
        return love;
      case PairType.friend:
        return friend;
      case PairType.crush:
        return crush;
    }
  }
}
