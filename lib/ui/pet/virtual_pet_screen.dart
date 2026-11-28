import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/models/pet_model.dart';
import '../../data/repositories/app_repository.dart';

class VirtualPetScreen extends StatefulWidget {
  final AppRepository appRepo;

  const VirtualPetScreen({super.key, required this.appRepo});

  @override
  State<VirtualPetScreen> createState() => _VirtualPetScreenState();
}

class _VirtualPetScreenState extends State<VirtualPetScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late VirtualPetModel _pet;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    final streak = widget.appRepo.activePairSpace?.currentStreak ?? 4;
    int initialStage = 1;
    if (streak >= 16) {
      initialStage = 4;
    } else if (streak >= 8) {
      initialStage = 3;
    } else if (streak >= 4) {
      initialStage = 2;
    }

    _pet = VirtualPetModel(
      id: 'shared_pet_1',
      pairId: widget.appRepo.activePairId ?? 'p1',
      petType: widget.appRepo.activePairType == PairType.friend ? PetType.cat : PetType.plant,
      name: widget.appRepo.activePairType == PairType.friend ? 'Whiskers' : 'Our Blossom',
      stage: initialStage,
      streakDays: streak,
      waterCount: 3,
      isThirsty: false,
      lastNourishedAt: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _nourishPet() {
    HapticFeedback.heavyImpact();
    setState(() {
      final newWater = _pet.waterCount + 1;
      int newStage = _pet.stage;
      if (newWater >= 5 && _pet.stage < 4) {
        newStage = _pet.stage + 1;
      }
      _pet = _pet.copyWith(
        waterCount: newWater,
        stage: newStage,
        isThirsty: false,
        lastNourishedAt: DateTime.now(),
      );
    });

    final isPlant = _pet.petType == PetType.plant;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isPlant ? '💧 You watered the plant! Growth +1' : '🐟 You fed the pet! Happiness +1'),
        backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _sharePetCard() {
    final title = _pet.petType == PetType.plant ? 'Our Love Blossom' : 'Our Friendship Companion';
    Share.share(
      '$title is currently at Stage ${_pet.stage} (${_pet.stageLabel}) with a ${_pet.streakDays}-day streak! 🌸🌱 Built on Love & Friends app.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final isPlant = _pet.petType == PetType.plant;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPlant ? 'Our Shared Blossom 🌱' : 'Our Companion 🐾'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share Growth Card',
            onPressed: _sharePetCard,
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info header
                Text(
                  isPlant
                    ? 'Grows only when BOTH of you check in daily!'
                    : 'Happy & thriving when both stay connected daily!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tokens.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Center Animated Pet / Plant Card
                Expanded(
                  child: Center(
                    child: TiltCard3D(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Stage Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: tokens.primary.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: tokens.primary),
                              ),
                              child: Text(
                                'STAGE ${_pet.stage} OF 4',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white, letterSpacing: 1),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Bouncing Animated Pet Emoji
                            AnimatedBuilder(
                              animation: _bounceController,
                              builder: (context, child) {
                                final offset = _bounceController.value * 12;
                                return Transform.translate(
                                  offset: Offset(0, -offset),
                                  child: child,
                                );
                              },
                              child: Text(
                                _pet.stageEmoji,
                                style: const TextStyle(fontSize: 100),
                              ),
                            ),
                            const SizedBox(height: 24),

                            Text(
                              _pet.name,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _pet.stageLabel,
                              style: TextStyle(fontSize: 14, color: tokens.accent, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 20),

                            // Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: (_pet.stage / 4.0),
                                minHeight: 8,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Day ${_pet.streakDays} Streak • ${_pet.waterCount} Daily Nourishes',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Action Button: Water or Feed
                ElevatedButton.icon(
                  onPressed: _nourishPet,
                  icon: Icon(isPlant ? Icons.water_drop_rounded : Icons.pets_rounded, size: 22),
                  label: Text(
                    isPlant ? 'Water Plant Together 💧' : 'Nourish Pet Together 🐟',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
