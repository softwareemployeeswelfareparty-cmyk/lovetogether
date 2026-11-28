import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../../data/models/gift_model.dart';
import '../../data/repositories/app_repository.dart';
import '../../services/ad_service.dart';

class VirtualGiftsScreen extends StatefulWidget {
  final AppRepository appRepo;

  const VirtualGiftsScreen({super.key, required this.appRepo});

  @override
  State<VirtualGiftsScreen> createState() => _VirtualGiftsScreenState();
}

class _VirtualGiftsScreenState extends State<VirtualGiftsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _coinBalance = 240;
  bool _isTamil = true;

  final List<GiftCatalogModel> _catalog = [
    GiftCatalogModel(
      id: 'g1',
      nameEn: 'Artisan Chocolate Box',
      nameTa: 'சுவையான சாக்லேட் பெட்டி',
      giftType: 'consumable',
      costCoins: 60,
      totalPortions: 14,
      emoji: '🍫',
      descriptionEn: 'Recipient enjoys 1 piece a day! You get notified.',
      descriptionTa: 'தினமும் ஒரு சாக்லேட் துண்டு சுவைக்கலாம். உங்களுக்கு நோட்டிபிகேஷன் வரும்.',
    ),
    GiftCatalogModel(
      id: 'g2',
      nameEn: 'Mini Bonsai Tree',
      nameTa: 'மினி போன்சாய் செடி',
      giftType: 'growing',
      costCoins: 80,
      totalPortions: 1,
      emoji: '🪴',
      descriptionEn: 'Needs daily watering and care from your partner.',
      descriptionTa: 'உங்கள் அன்பிற்குரியவர் தினமும் நீர் ஊற்றி பராமரிக்க வேண்டும்.',
    ),
    GiftCatalogModel(
      id: 'g3',
      nameEn: 'Rose Quartz Keepsake',
      nameTa: 'ரோஸ் குவார்ட்ஸ் டாலர்',
      giftType: 'keepsake',
      costCoins: 120,
      totalPortions: 1,
      emoji: '💎',
      descriptionEn: 'Saved permanently to your shared Story Timeline.',
      descriptionTa: 'உங்கள் கதை டைம்லைனில் நிரந்தரமாக சேமிக்கப்படும்.',
    ),
    GiftCatalogModel(
      id: 'g4',
      nameEn: 'Midnight Mystery Letter',
      nameTa: 'நள்ளிரவு ரகசிய கடிதம்',
      giftType: 'timed',
      costCoins: 50,
      totalPortions: 1,
      emoji: '💌',
      descriptionEn: 'Unlocks automatically at your chosen surprise time.',
      descriptionTa: 'நீங்கள் தேர்வு செய்யும் குறிப்பிட்ட நேரத்தில் மட்டுமே திறக்கும்.',
    ),
  ];

  final List<GiftSentModel> _activeGifts = [
    GiftSentModel(
      id: 'sent_1',
      pairId: 'p1',
      senderId: 'partner',
      recipientId: 'me',
      giftName: 'Belgian Truffles',
      giftType: 'consumable',
      message: 'One sweet treat for each day you brighten my life! ❤️',
      totalPortions: 14,
      portionsRemaining: 12,
      isUnwrapped: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    GiftSentModel(
      id: 'sent_2',
      pairId: 'p1',
      senderId: 'me',
      recipientId: 'partner',
      giftName: 'Mini Bonsai',
      giftType: 'growing',
      message: 'Let us grow this together like our friendship! 🪴',
      totalPortions: 1,
      portionsRemaining: 1,
      isUnwrapped: true,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _watchAdForCoins() {
    final adService = AdService();
    adService.showRewardedAd(
      rewardSpot: 'coins',
      currentScreen: 'virtual_gifts',
      onRewarded: (amount) {
        setState(() => _coinBalance += amount);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isTamil ? '+$amount நாணயங்கள் வரவு வைக்கப்பட்டது! 🪙' : '+$amount Coins earned! 🪙'),
            backgroundColor: Colors.amber[800],
          ),
        );
      },
    );
  }

  void _sendGift(GiftCatalogModel item) {
    if (_coinBalance < item.costCoins) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? 'நாணயங்கள் போதாது! வீடியோ பார்த்து நாணயங்கள் பெறவும்.' : 'Insufficient coins! Watch an ad to earn coins.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() {
      _coinBalance -= item.costCoins;
      _activeGifts.insert(
        0,
        GiftSentModel(
          id: 'sent_${DateTime.now().millisecondsSinceEpoch}',
          pairId: widget.appRepo.activePairId ?? 'p1',
          senderId: 'me',
          recipientId: 'partner',
          catalogId: item.id,
          giftName: _isTamil ? item.nameTa : item.nameEn,
          giftType: item.giftType,
          message: 'With all my love!',
          totalPortions: item.totalPortions,
          portionsRemaining: item.totalPortions,
          isUnwrapped: false,
          createdAt: DateTime.now(),
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isTamil ? '${item.nameTa} பரிசாக அனுப்பப்பட்டது! 🎁' : '${item.nameEn} sent with love! 🎁'),
        backgroundColor: Colors.pinkAccent,
      ),
    );
  }

  void _enjoyPortion(GiftSentModel gift) {
    if (gift.portionsRemaining <= 0) return;
    HapticFeedback.mediumImpact();

    setState(() {
      final index = _activeGifts.indexOf(gift);
      if (index != -1) {
        _activeGifts[index] = gift.copyWith(
          portionsRemaining: gift.portionsRemaining - 1,
        );
      }
    });

    final partner = widget.appRepo.activePairSpace?.partner?.displayName ?? 'Partner';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isTamil
              ? 'சுவைத்தீர்கள்! $partner-க்கு நோட்டிபிகேஷன் சென்றது (மீதம்: ${gift.portionsRemaining - 1}). செல்லப்பிராணிக்கும் உணவு கிடைத்தது! 🐾'
              : 'Enjoyed a piece! $partner notified (${gift.portionsRemaining - 1} left). Shared pet fed! 🐾',
        ),
        backgroundColor: Colors.deepPurpleAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isTamil ? 'பரிசுகள் & ஆச்சரியங்கள்' : 'Gifts & Surprises',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'காதல் மற்றும் நட்பிற்கான பரிசுகள்' : 'Consumables, Keepsakes & Mystery Boxes',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    // Language Switcher
                    GestureDetector(
                      onTap: () => setState(() => _isTamil = !_isTamil),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: tokens.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: tokens.primary.withOpacity(0.4)),
                        ),
                        child: Text(
                          _isTamil ? 'தமிழ்' : 'EN',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Coin Balance Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '$_coinBalance',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Watch Ad to Earn Coins Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: GestureDetector(
                  onTap: _watchAdForCoins,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber.shade700, Colors.orange.shade800],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _isTamil ? 'விளம்பரம் பார்த்து +50 நாணயங்கள் பெறவும்' : 'Watch Ad to Earn +50 Coins 🪙',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Tab Bar
              TabBar(
                controller: _tabController,
                indicatorColor: tokens.primary,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(text: _isTamil ? 'பரிசு பட்டியல்' : 'Gift Catalog'),
                  Tab(text: _isTamil ? 'பரிமாறிய பரிசுகள்' : 'Active Gifts'),
                ],
              ),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Catalog Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _catalog.length,
                      itemBuilder: (context, index) {
                        final item = _catalog[index];
                        return TiltCard3D(
                          child: GlassCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text(item.emoji, style: const TextStyle(fontSize: 36)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isTamil ? item.nameTa : item.nameEn,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _isTamil ? (item.descriptionTa ?? '') : (item.descriptionEn ?? ''),
                                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: tokens.primary.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              item.giftType.toUpperCase(),
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: tokens.primary),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text('🪙 ${item.costCoins}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 12)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => _sendGift(item),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: tokens.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  ),
                                  child: Text(_isTamil ? 'அனுப்பு' : 'Send', style: const TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Active Gifts Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _activeGifts.length,
                      itemBuilder: (context, index) {
                        final gift = _activeGifts[index];
                        final isConsumable = gift.giftType == 'consumable';

                        return GlassCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    gift.giftName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isConsumable ? '${gift.portionsRemaining} / ${gift.totalPortions} left' : 'Active',
                                      style: const TextStyle(fontSize: 11, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              if (gift.message != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '"${gift.message}"',
                                  style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white70, fontSize: 13),
                                ),
                              ],
                              const SizedBox(height: 12),
                              if (isConsumable && gift.recipientId == 'me')
                                ElevatedButton.icon(
                                  onPressed: gift.portionsRemaining > 0 ? () => _enjoyPortion(gift) : null,
                                  icon: const Icon(Icons.cookie_rounded, size: 16),
                                  label: Text(_isTamil ? 'இன்றைய துண்டை சுவைக்கவும் 🍫' : 'Enjoy Today\'s Piece 🍫'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: tokens.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Bottom Adaptive Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'virtual_gifts'),
            ],
          ),
        ),
      ),
    );
  }
}
