import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../services/ad_service.dart';

class PremiumSubscriptionScreen extends StatefulWidget {
  final PairType pairType;

  const PremiumSubscriptionScreen({
    super.key,
    this.pairType = PairType.love,
  });

  @override
  State<PremiumSubscriptionScreen> createState() => _PremiumSubscriptionScreenState();
}

class _PremiumSubscriptionScreenState extends State<PremiumSubscriptionScreen> {
  final AdService _adService = AdService();
  bool _isTamil = true;

  void _togglePremiumMock() {
    HapticFeedback.heavyImpact();
    final newStatus = !_adService.isPremium;
    _adService.setPremium(newStatus);
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus
              ? (_isTamil ? 'ப்ரீமியம் செயல்படுத்தப்பட்டது! விளம்பரங்கள் முற்றிலும் நீக்கப்பட்டது.' : 'Premium activated! All ads removed.')
              : (_isTamil ? 'விளம்பர ஆதரவு பயன்முறைக்கு மாற்றப்பட்டது.' : 'Reverted to Ad-supported tier.'),
        ),
        backgroundColor: Colors.pinkAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);
    final isPremium = _adService.isPremium;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedMeshGradientBackground(
        pairType: widget.pairType,
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        _isTamil ? 'ப்ரீமியம் (விளம்பரங்களை நீக்கு)' : 'Love Plus Premium',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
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
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Badge
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.star_rounded, size: 52, color: Colors.white),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        _isTamil ? '100% விளம்பரமில்லா அனுபவம்' : '100% Ad-Free Experience',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isTamil
                            ? 'தடையற்ற காதல் மற்றும் நட்பு பகிர்வு தருணங்கள்.'
                            : 'Pure, uninterrupted moments for you and your partner.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: tokens.textSecondary),
                      ),
                      const SizedBox(height: 32),

                      // Benefits List
                      GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _buildBenefitRow(
                              Icons.block_rounded,
                              _isTamil ? 'ஜீரோ விளம்பரங்கள்' : 'Zero Banner or Interstitial Ads',
                              _isTamil ? 'செயலியில் எங்குமே விளம்பரம் இல்லை' : 'No disruptions across any screens',
                            ),
                            const Divider(color: Colors.white12, height: 24),
                            _buildBenefitRow(
                              Icons.all_inclusive_rounded,
                              _isTamil ? 'வரம்பற்ற ஸ்ட்ரீக் மீட்டெடுப்புகள்' : 'Unlimited Streak Freezes',
                              _isTamil ? 'ஸ்ட்ரீக் உடைந்துவிடும் என்ற பயமில்லை' : 'Never lose your hard-earned streak',
                            ),
                            const Divider(color: Colors.white12, height: 24),
                            _buildBenefitRow(
                              Icons.card_giftcard_rounded,
                              _isTamil ? 'பிரத்யேக பரிசுகள் & தோற்றங்கள்' : 'Exclusive Gifts & Pet Skins',
                              _isTamil ? 'ப்ரீமியம் சகுரா மற்றும் தங்க தோற்றங்கள்' : 'Access gold pet skins and rare gifts',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      // Feature Flag Toggle (Play Billing Entitlement Check Placeholder)
                      ElevatedButton.icon(
                        onPressed: _togglePremiumMock,
                        icon: Icon(isPremium ? Icons.check_circle_rounded : Icons.star_rounded),
                        label: Text(
                          isPremium
                              ? (_isTamil ? 'ப்ரீமியம் செயலில் உள்ளது (Active)' : 'Premium Entitlement Active')
                              : (_isTamil ? 'ப்ரீமியம் செயல்படுத்து (Mock Switch)' : 'Activate Premium Entitlement'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPremium ? Colors.green : tokens.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isTamil
                            ? 'கூகிள் பிளே பில்லிங் விரைவில் அதிகாரப்பூர்வமாக வெளியிடப்படும்.'
                            : 'Google Play Billing subscription will be integrated upon official release.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, color: Colors.white38),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.amber, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
              Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
