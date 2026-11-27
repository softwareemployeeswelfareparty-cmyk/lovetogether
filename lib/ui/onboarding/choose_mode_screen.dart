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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Choose Your First Connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You can add more connections later. Each connection is its own isolated pair space.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 36),

                // 1. Love Mode Selection Card
                Expanded(
                  child: TiltCard3D(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedType = PairType.love);
                    },
                    child: GlassCard(
                      backgroundColor: _selectedType == PairType.love
                          ? const Color(0xFFFF3366).withOpacity(0.25)
                          : Colors.white.withOpacity(0.05),
                      borderColor: _selectedType == PairType.love
                          ? const Color(0xFFFF3366)
                          : Colors.white.withOpacity(0.12),
                      borderWidth: _selectedType == PairType.love ? 2.5 : 1.0,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFFFF3366), Color(0xFFFF758C)],
                              ),
                            ),
                            child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Couple Space (Love)',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Romantic milestones, deeper intimacy, soft pink aesthetics, and couple challenge tasks.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Color(0xFFF9D2E0), height: 1.35),
                          ),
                          if (_selectedType == PairType.love) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF3366),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('SELECTED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Friend Mode Selection Card
                Expanded(
                  child: TiltCard3D(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedType = PairType.friend);
                    },
                    child: GlassCard(
                      backgroundColor: _selectedType == PairType.friend
                          ? const Color(0xFF6C5CE7).withOpacity(0.25)
                          : Colors.white.withOpacity(0.05),
                      borderColor: _selectedType == PairType.friend
                          ? const Color(0xFF6C5CE7)
                          : Colors.white.withOpacity(0.12),
                      borderWidth: _selectedType == PairType.friend ? 2.5 : 1.0,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
                              ),
                            ),
                            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Bestie Space (Friend)',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Playful chaos, inside jokes, hype energy, starry vibrant theme, and friendship streaks.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Color(0xFFD2D8F9), height: 1.35),
                          ),
                          if (_selectedType == PairType.friend) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C5CE7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('SELECTED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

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
}
