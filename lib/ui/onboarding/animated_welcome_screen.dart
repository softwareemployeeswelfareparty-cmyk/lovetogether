import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import 'choose_mode_screen.dart';

class OnboardingPageData {
  final String title;
  final String subtitle;
  final IconData icon;
  final PairType type;

  const OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
  });
}

class AnimatedWelcomeScreen extends StatefulWidget {
  final VoidCallback onFinishOnboarding;

  const AnimatedWelcomeScreen({super.key, required this.onFinishOnboarding});

  @override
  State<AnimatedWelcomeScreen> createState() => _AnimatedWelcomeScreenState();
}

class _AnimatedWelcomeScreenState extends State<AnimatedWelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPageData> _pages = const [
    OnboardingPageData(
      title: 'Keep The Flame Alive',
      subtitle: 'Daily shared streaks and activities that bring couples and best friends closer every single day.',
      icon: Icons.local_fire_department_rounded,
      type: PairType.love,
    ),
    OnboardingPageData(
      title: '30 Days of Memories',
      subtitle: 'A curated journey of questions, quizzes, mini-games, and small real-life tasks designed for two.',
      icon: Icons.calendar_month_rounded,
      type: PairType.love,
    ),
    OnboardingPageData(
      title: 'Listen Together In Sync',
      subtitle: 'Stream songs in real-time with instant reactions, no matter how many miles keep you apart.',
      icon: Icons.headphones_rounded,
      type: PairType.friend,
    ),
    OnboardingPageData(
      title: '100% Private Pair Spaces',
      subtitle: 'No public feeds, no followers. Only you and your special person in an end-to-end isolated haven.',
      icon: Icons.lock_outline_rounded,
      type: PairType.love,
    ),
  ];

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChooseModeScreen(onComplete: widget.onFinishOnboarding),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPageData = _pages[_currentPage];
    final tokens = AppThemeTokens.of(currentPageData.type);

    return Scaffold(
      body: AnimatedMeshGradientBackground(
        pairType: currentPageData.type,
        child: SafeArea(
          child: Column(
            children: [
              // Top Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, top: 8),
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChooseModeScreen(onComplete: widget.onFinishOnboarding),
                        ),
                      );
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(color: tokens.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    final pageTokens = AppThemeTokens.of(page.type);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // 3D-styled Icon Orb
                          Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: pageTokens.accentGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: pageTokens.primary.withOpacity(0.5),
                                  blurRadius: 36,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Icon(
                              page.icon,
                              color: Colors.white,
                              size: 64,
                            ),
                          ),
                          const SizedBox(height: 44),

                          // Text Content in Glass Card
                          GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                            child: Column(
                              children: [
                                Text(
                                  page.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  page.subtitle,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: pageTokens.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom Pagination & CTA
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Indicators
                    Row(
                      children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 6),
                          width: _currentPage == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == i ? tokens.primary : tokens.textSecondary.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),

                    // Next / Get Started Button
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tokens.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
