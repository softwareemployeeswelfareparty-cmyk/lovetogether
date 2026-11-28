import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import 'profile_setup_screen.dart';

class ChooseModeScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const ChooseModeScreen({super.key, required this.onComplete});

  @override
  State<ChooseModeScreen> createState() => _ChooseModeScreenState();
}

class _ChooseModeScreenState extends State<ChooseModeScreen> {
  PairType _selectedType = PairType.love;

  void _continue() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileSetupScreen(
          initialType: _selectedType,
          onComplete: widget.onComplete,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(_selectedType);

    return Scaffold(
      body: AnimatedMeshGradientBackground(
        pairType: _selectedType,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Choose Your First Connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Each connection has its own isolated pair space and dynamic theme.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),

                // 3 Mode Selection Cards
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // 1. Love Mode Selection Card
                      _buildModeCard(
                        type: PairType.love,
                        title: 'Couple Space (Love)',
                        subtitle: 'Romantic milestones, intimacy, floating hearts & couple challenge tasks.',
                        icon: Icons.favorite_rounded,
                        primaryColor: const Color(0xFFFF3366),
                        gradientColors: const [Color(0xFFFF3366), Color(0xFFFF758C)],
                        textColor: const Color(0xFFF9D2E0),
                      ),
                      const SizedBox(height: 14),

                      // 2. Friend Mode Selection Card
                      _buildModeCard(
                        type: PairType.friend,
                        title: 'Bestie Space (Friend)',
                        subtitle: 'Playful chaos, inside jokes, hype energy, starry vibrant theme & streaks.',
                        icon: Icons.auto_awesome_rounded,
                        primaryColor: const Color(0xFF6C5CE7),
                        gradientColors: const [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
                        textColor: const Color(0xFFD2D8F9),
                      ),
                      const SizedBox(height: 14),

                      // 3. Crush Mode Selection Card
                      _buildModeCard(
                        type: PairType.crush,
                        title: 'Crush Space (Crush)',
                        subtitle: 'Soft, private, dreamy. Private moments diary, courage ladder & secret playlist.',
                        icon: Icons.wb_twilight_rounded,
                        primaryColor: const Color(0xFFA29BFE),
                        gradientColors: const [Color(0xFFA29BFE), Color(0xFFE056FD)],
                        textColor: const Color(0xFFE5DEFF),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Continue Button
                ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Continue to Profile Setup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required PairType type,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color primaryColor,
    required List<Color> gradientColors,
    required Color textColor,
  }) {
    final isSelected = _selectedType == type;

    return TiltCard3D(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedType = type);
      },
      child: GlassCard(
        backgroundColor: isSelected ? primaryColor.withOpacity(0.25) : Colors.white.withOpacity(0.05),
        borderColor: isSelected ? primaryColor : Colors.white.withOpacity(0.12),
        borderWidth: isSelected ? 2.5 : 1.0,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: gradientColors),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('SELECTED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textColor, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
