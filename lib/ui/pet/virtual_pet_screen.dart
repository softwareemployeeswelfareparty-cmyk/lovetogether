import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/models/pet_model.dart';
import '../../data/repositories/app_repository.dart';
import '../connections/connection_requests_screen.dart';

class VirtualPetScreen extends StatefulWidget {
  final AppRepository appRepo;

  const VirtualPetScreen({super.key, required this.appRepo});

  @override
  State<VirtualPetScreen> createState() => _VirtualPetScreenState();
}

class _VirtualPetScreenState extends State<VirtualPetScreen>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _growthController;
  late Animation<double> _growthScale;
  VirtualPetModel? _pet;
  bool _isLoading = true;
  bool _isTamil = true;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _growthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _growthScale = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _growthController, curve: Curves.elasticOut),
    );

    _loadPet();
  }

  Future<void> _loadPet() async {
    try {
      final pet = await widget.appRepo.getPetForActivePair();
      if (mounted) {
        setState(() {
          _pet = pet ?? _createFallbackPet();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _pet = _createFallbackPet();
          _isLoading = false;
        });
      }
    }
  }

  VirtualPetModel _createFallbackPet() {
    final isFriend = widget.appRepo.activePairType == PairType.friend;
    return VirtualPetModel(
      id: 'local_preview_pet',
      pairId: widget.appRepo.activePairId ?? 'preview',
      name: isFriend ? 'Starry' : 'Blossom',
      petType: isFriend ? PetType.starCreature : PetType.heartPlant,
      skin: 'default',
      stage: 1,
      streakDays: widget.appRepo.activePairSpace?.currentStreak ?? 0,
      isSad: false,
      bothCheckedInToday: false,
      unlockedSkins: ['default'],
      waterCount: 3,
      lastNourishedAt: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _growthController.dispose();
    super.dispose();
  }

  Future<void> _nourishPet() async {
    if (_pet == null) return;
    HapticFeedback.heavyImpact();
    _growthController.forward(from: 0.0);

    final updated = await widget.appRepo.nourishActivePet(_pet!.id);
    if (mounted) {
      setState(() => _pet = updated ?? _pet!.copyWith(
        waterCount: _pet!.waterCount + 1,
        isSad: false,
        lastNourishedAt: DateTime.now(),
      ));
      final isPlant = _pet!.petType == PetType.heartPlant;
      final msg = _isTamil
          ? (isPlant ? '💧 செடிக்கு நீர் ஊற்றினீர்கள்! உற்சாகம் +1' : '🐟 செல்லப்பிராணிக்கு உணவளித்தீர்கள்! மகிழ்ச்சி +1')
          : (isPlant ? '💧 Watered our shared plant together! +1' : '🐟 Fed our shared companion together! +1');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showRenameDialog() {
    if (_pet == null) return;
    final controller = TextEditingController(text: _pet!.name);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _isTamil ? 'பெயரை மாற்றவும்' : 'Rename Shared Companion',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isTamil
                  ? 'இருவரும் எந்த நேரத்திலும் செல்லப்பிராணியின் பெயரை மாற்றிக்கொள்ளலாம்:'
                  : 'Both of you can choose and update its name at any time:',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'புதிய பெயர்...' : 'Enter new name...',
                hintStyle: const TextStyle(color: Colors.white38),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_isTamil ? 'ரத்து' : 'Cancel', style: const TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await widget.appRepo.renameActivePet(_pet!.id, newName);
                setState(() => _pet = _pet!.copyWith(name: newName));
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
            ),
            child: Text(_isTamil ? 'சேமி' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showSkinsSheet() {
    if (_pet == null) return;
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1428),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final allSkins = [
            {'id': 'default', 'nameEn': 'Default Skin', 'nameTa': 'இயல்பு நிலை', 'req': 'Day 1', 'unlocked': true},
            {'id': 'golden_glow', 'nameEn': 'Golden Glow ✨', 'nameTa': 'தங்க ஒளி ✨', 'req': 'Day 7 Streak', 'unlocked': _pet!.unlockedSkins.contains('golden_glow')},
            {'id': 'sakura_bloom', 'nameEn': 'Sakura Blossom 🌸', 'nameTa': 'சகுரா மலர் 🌸', 'req': 'Day 30 Streak', 'unlocked': _pet!.unlockedSkins.contains('sakura_bloom')},
            {'id': 'celestial_aura', 'nameEn': 'Celestial Aura 🌌', 'nameTa': 'விண்வெளி ஒளி 🌌', 'req': 'Day 100 Streak', 'unlocked': _pet!.unlockedSkins.contains('celestial_aura')},
          ];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isTamil ? 'மைல்ஸ்டோன் தோற்றங்கள் (Skins)' : 'Milestone Skins',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Day ${_pet!.streakDays} Streak',
                      style: TextStyle(color: tokens.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...allSkins.map((s) {
                  final skinId = s['id'] as String;
                  final isUnlocked = s['unlocked'] as bool;
                  final isCurrent = _pet!.skin == skinId;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? tokens.primary.withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent ? tokens.primary : Colors.white12,
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        isUnlocked ? Icons.palette_rounded : Icons.lock_rounded,
                        color: isUnlocked ? tokens.primary : Colors.white38,
                      ),
                      title: Text(
                        _isTamil ? s['nameTa'] as String : s['nameEn'] as String,
                        style: TextStyle(
                          color: isUnlocked ? Colors.white : Colors.white38,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        s['req'] as String,
                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                      ),
                      trailing: isCurrent
                          ? const Icon(Icons.check_circle_rounded, color: Colors.greenAccent)
                          : (isUnlocked
                              ? TextButton(
                                  onPressed: () async {
                                    await widget.appRepo.changeActivePetSkin(_pet!.id, skinId);
                                    setState(() => _pet = _pet!.copyWith(skin: skinId));
                                    setSheetState(() {});
                                  },
                                  child: Text(_isTamil ? 'தேர்வுசெய்' : 'Equip'),
                                )
                              : null),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _sharePetCard() {
    if (_pet == null) return;
    final isPlant = _pet!.petType == PetType.heartPlant;
    final title = isPlant ? 'Our Love Blossom 🌱' : 'Our Companion 🐾';
    Share.share(
      '$title "${_pet!.name}" is at Stage ${_pet!.stage} (${_pet!.stageLabel}) with a ${_pet!.streakDays}-day streak! 🌸\nGrows strictly when both check in daily on Love App ❤️\nhttps://love.app',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final pet = _pet ?? _createFallbackPet();
    final isPlant = pet.petType == PetType.heartPlant;
    final isPaired = widget.appRepo.activePairId != null &&
        widget.appRepo.activePairSpace?.partner.handle != '@connect';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isPlant
              ? (_isTamil ? 'பகிரப்பட்ட செடி 🌱' : 'Our Shared Blossom 🌱')
              : (_isTamil ? 'செல்லப்பிராணி 🐾' : 'Our Shared Pet 🐾'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Skins',
            onPressed: _showSkinsSheet,
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share Card',
            onPressed: _sharePetCard,
          ),
        ],
      ),
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isPaired)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: tokens.primary.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tokens.primary.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isTamil
                                ? 'தனிப்பயன் முன்னோட்டம்: உங்கள் பார்ட்னரை இணைத்தால் இருவரும் சேர்ந்து வளர்க்கலாம்!'
                                : 'Solo Preview: Connect with your partner to grow together!',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ConnectionRequestsScreen(appRepo: widget.appRepo),
                              ),
                            );
                          },
                          child: Text(
                            _isTamil ? 'இணை' : 'Connect',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Bilingual Language Switcher & Rules Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _isTamil
                            ? 'இருவரும் தினமும் செக்-இன் செய்தால் மட்டுமே வளரும்!'
                            : 'Grows strictly when BOTH partners check in daily!',
                        style: TextStyle(color: tokens.textSecondary, fontSize: 12),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isTamil = !_isTamil),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: tokens.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: tokens.primary.withOpacity(0.4)),
                        ),
                        child: Text(
                          _isTamil ? 'தமிழ்' : 'EN',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Streak broken Recovery Banner (Never dies!)
                if (pet.isSad)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Text('🥀', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isTamil
                                ? 'ஸ்ட்ரீக் விடுபட்டதால் செடி வாடியுள்ளது (இது இறக்காது!). இன்று இருவரும் செக்-இன் செய்து புதுப்பிக்கவும்!'
                                : 'Streak missed! Your pet is sad today (never dies!). Complete today’s check-in to recover!',
                            style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Center Animated Card
                Expanded(
                  child: Center(
                    child: TiltCard3D(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Milestone Stage Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: tokens.primary.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: tokens.primary),
                                  ),
                                  child: Text(
                                    _isTamil ? 'நிலை ${pet.stage} / 4' : 'STAGE ${pet.stage} OF 4',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white, letterSpacing: 1),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    pet.streakDays >= 100
                                        ? '🌟 Day 100+'
                                        : (pet.streakDays >= 30
                                            ? '🌸 Day 30+'
                                            : (pet.streakDays >= 7 ? '✨ Day 7+' : '🌱 Day 1-6')),
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Bouncing Animated Pet Emoji with Elastic Growth Scale
                            ScaleTransition(
                              scale: _growthScale,
                              child: AnimatedBuilder(
                                animation: _bounceController,
                                builder: (context, child) {
                                  final offset = _bounceController.value * 12;
                                  return Transform.translate(
                                    offset: Offset(0, -offset),
                                    child: child,
                                  );
                                },
                                child: Text(
                                  pet.petEmoji,
                                  style: const TextStyle(fontSize: 96),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Interactive Name with Rename Icon
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  pet.name,
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  icon: const Icon(Icons.edit_rounded, size: 18, color: Colors.white70),
                                  tooltip: 'Rename',
                                  onPressed: _showRenameDialog,
                                ),
                              ],
                            ),
                            Text(
                              pet.stageTitle,
                              style: TextStyle(fontSize: 14, color: tokens.accent, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 18),

                            // Milestone Progress Bar (Stages at Day 7 / 30 / 100)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: (pet.streakDays / 100.0).clamp(0.05, 1.0),
                                minHeight: 8,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Day ${pet.streakDays} Streak',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70),
                                ),
                                Text(
                                  pet.streakDays >= 100
                                      ? 'Max Evolution 🏆'
                                      : (pet.streakDays >= 30
                                          ? 'Next: Day 100'
                                          : (pet.streakDays >= 7 ? 'Next: Day 30' : 'Next: Day 7')),
                                  style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Action Button: Water or Feed
                ElevatedButton.icon(
                  onPressed: _nourishPet,
                  icon: Icon(isPlant ? Icons.water_drop_rounded : Icons.pets_rounded, size: 22),
                  label: Text(
                    isPlant
                        ? (_isTamil ? 'ஒன்றாக நீர் ஊற்றவும் 💧' : 'Water Plant Together 💧')
                        : (_isTamil ? 'உணவளித்து மகிழவும் 🐟' : 'Nourish Pet Together 🐟'),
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
