import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/utils/deep_links.dart';

class AppreciationTemplate {
  final String id;
  final String category; // 'thank_you', 'sorry', 'proud', 'miss_you', 'favorite'
  final String titleEn;
  final String titleTa;
  final String subtitleEn;
  final String subtitleTa;
  final String defaultMessageEn;
  final String defaultMessageTa;
  final String emoji;
  final List<Color> gradientColors;

  const AppreciationTemplate({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleTa,
    required this.subtitleEn,
    required this.subtitleTa,
    required this.defaultMessageEn,
    required this.defaultMessageTa,
    required this.emoji,
    required this.gradientColors,
  });
}

class AppreciationCardsScreen extends StatefulWidget {
  final PairType pairType;
  final String? partnerName;

  const AppreciationCardsScreen({
    super.key,
    this.pairType = PairType.love,
    this.partnerName,
  });

  @override
  State<AppreciationCardsScreen> createState() => _AppreciationCardsScreenState();
}

class _AppreciationCardsScreenState extends State<AppreciationCardsScreen> {
  final GlobalKey _cardRepaintKey = GlobalKey();
  bool _isTamil = true;
  late AppreciationTemplate _activeTemplate;
  final TextEditingController _customNoteController = TextEditingController();

  static const List<AppreciationTemplate> templates = [
    AppreciationTemplate(
      id: 'thank_you_1',
      category: 'thank_you',
      titleEn: 'Thank You For Being You',
      titleTa: 'நீ இருப்பதற்கு நெஞ்சார்ந்த நன்றி',
      subtitleEn: 'From the bottom of my heart',
      subtitleTa: 'என் இதயத்தின் ஆழத்திலிருந்து...',
      defaultMessageEn: 'Thank you for always standing by my side, listening without judgment, and making my world infinitely warmer.',
      defaultMessageTa: 'எப்போதும் என் பக்கம் நின்று, என்னை புரிந்துகொண்டு, என் உலகத்தை அழகாக்கியதற்கு என் மனமார்ந்த நன்றி அன்பே!',
      emoji: '💖',
      gradientColors: [Color(0xFFFF758C), Color(0xFFFF7EB3)],
    ),
    AppreciationTemplate(
      id: 'sorry_1',
      category: 'sorry',
      titleEn: 'I Am Truly Sorry',
      titleTa: 'என்னை மன்னித்துவிடு',
      subtitleEn: 'I value us more than my pride',
      subtitleTa: 'என் பிடிவாதத்தை விட நீ தான் எனக்கு முக்கியம்',
      defaultMessageEn: 'I hurt you and I deeply regret it. My intention was never to cause you pain. Please forgive me, you mean everything to me.',
      defaultMessageTa: 'தெரிந்தோ தெரியாமலோ உன் மனதை காயப்படுத்தியிருந்தால் என்னை மன்னித்துவிடு. நீ இல்லாமல் என் உலகம் முழுமையடையாது!',
      emoji: '🥺',
      gradientColors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    ),
    AppreciationTemplate(
      id: 'proud_1',
      category: 'proud',
      titleEn: 'So Proud of You!',
      titleTa: 'உன்னை நினைத்து பெருமைப்படுகிறேன்',
      subtitleEn: 'You are doing amazing',
      subtitleTa: 'உன் விடாமுயற்சிக்கு வெற்றி நிச்சயம்',
      defaultMessageEn: 'I see how hard you work every day even when it gets tough. You inspire me and I am your biggest cheerleader!',
      defaultMessageTa: 'நீ படும் கஷ்டங்களையும் எடுக்கும் முயற்சிகளையும் நான் பார்த்துக்கொண்டு தான் இருக்கிறேன். உன்னை நினைத்து நான் எப்போதும் பெருமைப்படுவேன்!',
      emoji: '🌟',
      gradientColors: [Color(0xFFF39C12), Color(0xFFF1C40F)],
    ),
    AppreciationTemplate(
      id: 'miss_you_1',
      category: 'miss_you',
      titleEn: 'Thinking of You',
      titleTa: 'ஒவ்வொரு நொடியும் உன் நினைவாக...',
      subtitleEn: 'Distance means nothing',
      subtitleTa: 'தூரம் நம்மை பிரிக்க முடியாது',
      defaultMessageEn: 'No matter how far apart we are or how busy the day gets, you are always the first and last thought on my mind.',
      defaultMessageTa: 'நாம் எவ்வளவு தொலைவில் இருந்தாலும், என் நினைவுகளில் நீ எப்போதும் என்னோடு தான் இருக்கிறாய். உன்னை மிகவும் தவறவிடுகிறேன்!',
      emoji: '🌙',
      gradientColors: [Color(0xFF00CEC9), Color(0xFF81ECEC)],
    ),
    AppreciationTemplate(
      id: 'favorite_1',
      category: 'favorite',
      titleEn: 'My Favorite Person',
      titleTa: 'நீ தான் எனக்கு எல்லாமே!',
      subtitleEn: 'Forever and always',
      subtitleTa: 'எப்போதுமே என் ஸ்பெஷல்',
      defaultMessageEn: 'In a world full of billions of people, my eyes, heart and peace will always choose you over and over again.',
      defaultMessageTa: 'இந்த உலகத்தில் பல கோடி மனிதர்கள் இருக்கலாம், ஆனால் என் அமைதியும் மகிழ்ச்சியும் உன்னிடம் மட்டுமே இருக்கிறது!',
      emoji: '✨',
      gradientColors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _activeTemplate = templates[0];
    _customNoteController.text = _isTamil ? _activeTemplate.defaultMessageTa : _activeTemplate.defaultMessageEn;
  }

  void _onSelectTemplate(AppreciationTemplate template) {
    HapticFeedback.selectionClick();
    setState(() {
      _activeTemplate = template;
      _customNoteController.text = _isTamil ? template.defaultMessageTa : template.defaultMessageEn;
    });
  }

  void _toggleLanguage() {
    HapticFeedback.selectionClick();
    setState(() {
      _isTamil = !_isTamil;
      _customNoteController.text = _isTamil ? _activeTemplate.defaultMessageTa : _activeTemplate.defaultMessageEn;
    });
  }

  Future<void> _shareCard() async {
    HapticFeedback.mediumImpact();
    try {
      final boundary = _cardRepaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/appreciation_card_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      final title = _isTamil ? _activeTemplate.titleTa : _activeTemplate.titleEn;
      final note = _customNoteController.text.trim();
      final shareText = '$title ${_activeTemplate.emoji}\n"$note"\n\nSent with Love App ❤️\n${DeepLinkHandler.playStoreUrl}';

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: shareText,
        subject: title,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing card: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _sendToPartner() {
    HapticFeedback.heavyImpact();
    final partner = widget.partnerName ?? 'Partner';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.mark_email_read_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _isTamil
                  ? 'கார்டு $partner-க்கு வெற்றிகரமாக அனுப்பப்பட்டது! 💌'
                  : 'Appreciation card delivered to $partner! 💌',
              ),
            ),
          ],
        ),
        backgroundColor: _activeTemplate.gradientColors.first,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);
    final partner = widget.partnerName ?? (widget.pairType == PairType.love ? 'Partner' : 'Bestie');

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedMeshGradientBackground(
        pairType: widget.pairType,
        child: SafeArea(
          child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                              _isTamil ? 'அன்பு & மன்னிப்பு கார்டுகள்' : 'Appreciation Cards',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _isTamil ? '$partner-க்கு கார்டு அனுப்புங்கள்' : 'For $partner',
                              style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      // Language Toggle (Tamil / English)
                      GestureDetector(
                        onTap: _toggleLanguage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: tokens.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: tokens.primary.withOpacity(0.4)),
                          ),
                          child: Text(
                            _isTamil ? 'தமிழ் ⇄ EN' : 'EN ⇄ தமிழ்',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Horizontal Category / Template Picker
                SizedBox(
                  height: 52,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: templates.length,
                    itemBuilder: (context, index) {
                      final item = templates[index];
                      final isSelected = item.id == _activeTemplate.id;
                      final label = _isTamil ? item.titleTa : item.titleEn;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Text(item.emoji),
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (_) => _onSelectTemplate(item),
                          selectedColor: item.gradientColors.first.withOpacity(0.4),
                          backgroundColor: Colors.white.withOpacity(0.06),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? item.gradientColors.first : Colors.white12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Main Scrollable Area with Card Preview
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // RepaintBoundary for high-res PNG capture & share
                        RepaintBoundary(
                          key: _cardRepaintKey,
                          child: TiltCard3D(
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(minHeight: 340),
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _activeTemplate.gradientColors.first.withOpacity(0.85),
                                    _activeTemplate.gradientColors.last.withOpacity(0.65),
                                    const Color(0xFF1E1428).withOpacity(0.95),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: _activeTemplate.gradientColors.first.withOpacity(0.5),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _activeTemplate.gradientColors.first.withOpacity(0.3),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Floating Emoji Badge
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.18),
                                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _activeTemplate.emoji,
                                      style: const TextStyle(fontSize: 38),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Card Title
                                  Text(
                                    _isTamil ? _activeTemplate.titleTa : _activeTemplate.titleEn,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),

                                  // Subtitle
                                  Text(
                                    _isTamil ? _activeTemplate.subtitleTa : _activeTemplate.subtitleEn,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Decorative Divider
                                  Container(
                                    width: 60,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Message Box
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.25),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.white12),
                                    ),
                                    child: Text(
                                      _customNoteController.text.isNotEmpty
                                          ? _customNoteController.text
                                          : (_isTamil ? _activeTemplate.defaultMessageTa : _activeTemplate.defaultMessageEn),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.5,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Footer
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.favorite, size: 14, color: Colors.pinkAccent),
                                      const SizedBox(width: 6),
                                      Text(
                                        'To $partner with Love',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white.withOpacity(0.7),
                                          letterSpacing: 1.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Editable Note Area
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _isTamil ? 'செய்தியை மாற்றியமைக்கவும்:' : 'Personalize Your Message:',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _customNoteController.text = _isTamil
                                            ? _activeTemplate.defaultMessageTa
                                            : _activeTemplate.defaultMessageEn;
                                      });
                                    },
                                    child: Text(
                                      _isTamil ? 'மீட்டமை' : 'Reset',
                                      style: TextStyle(color: tokens.primary, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _customNoteController,
                                maxLines: 3,
                                onChanged: (val) => setState(() {}),
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.06),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: tokens.primary),
                                  ),
                                  hintText: _isTamil ? 'உங்கள் சொந்த வார்த்தைகளில் எழுதலாம்...' : 'Write your own heartfelt message...',
                                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons: Send to Partner & Share to WhatsApp/Story
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _sendToPartner,
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: Text(_isTamil ? 'அனுப்பு' : 'Send to Partner'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _activeTemplate.gradientColors.first,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _shareCard,
                                icon: const Icon(Icons.share_rounded, size: 18),
                                label: Text(_isTamil ? 'பகிர் (Story)' : 'Share Card'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: tokens.primary.withOpacity(0.6), width: 1.5),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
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
}
