import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../data/models/gift_model.dart';
import '../../data/repositories/app_repository.dart';

class OpenWhenLettersScreen extends StatefulWidget {
  final AppRepository appRepo;

  const OpenWhenLettersScreen({super.key, required this.appRepo});

  @override
  State<OpenWhenLettersScreen> createState() => _OpenWhenLettersScreenState();
}

class _OpenWhenLettersScreenState extends State<OpenWhenLettersScreen> {
  bool _isTamil = true;

  final List<OpenWhenLetterModel> _letters = [
    OpenWhenLetterModel(
      id: 'let_1',
      pairId: 'p1',
      senderId: 'partner',
      recipientId: 'me',
      topicLabel: 'Open when you miss me... 🌙',
      letterText: 'No matter the physical distance, remember that my heart beats in sync with yours. Look up at the stars tonight—we are looking at the exact same sky! Always here for you.',
      isOpened: true,
      openedAt: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    OpenWhenLetterModel(
      id: 'let_2',
      pairId: 'p1',
      senderId: 'partner',
      recipientId: 'me',
      topicLabel: 'Open when you had an exhausting day... ☕',
      letterText: 'Take a deep breath and let your shoulders drop. You gave your absolute best today. You are so resilient and I am endlessly proud of you. Rest now, tomorrow is a fresh canvas.',
      isOpened: false,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    OpenWhenLetterModel(
      id: 'let_3',
      pairId: 'p1',
      senderId: 'me',
      recipientId: 'partner',
      topicLabel: 'Open when you need a good laugh... 😂',
      letterText: 'Remember the time we completely lost our way, walked 5 kilometers in the wrong direction, and ended up having the best ice cream ever? Everything with you turns into a happy adventure.',
      isOpened: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  void _openLetter(OpenWhenLetterModel letter) {
    if (letter.recipientId != 'me') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? 'இந்த கடிதம் உங்கள் பார்ட்னருக்காக நீங்கள் எழுதியது!' : 'This letter was written by you for your partner!'),
          backgroundColor: Colors.white24,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() {
      final idx = _letters.indexOf(letter);
      if (idx != -1) {
        _letters[idx] = letter.copyWith(
          isOpened: true,
          openedAt: DateTime.now(),
        );
      }
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Text('💌', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                letter.topicLabel,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Text(
            letter.letterText,
            style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.white),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
            ),
            child: Text(_isTamil ? 'மூடு' : 'Close & Keep in Heart'),
          ),
        ],
      ),
    );
  }

  void _writeNewLetter() {
    final topicCtrl = TextEditingController();
    final contentCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _isTamil ? 'புதிய "Open When..." கடிதம்' : 'Write "Open When..." Letter',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: topicCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'எ.கா: "உனக்கு கவலையாக இருக்கும்போது..."' : 'e.g. "Open when you feel lonely..."',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'உங்கள் அன்பான கடிதம்...' : 'Write your comforting words...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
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
            onPressed: () {
              final topic = topicCtrl.text.trim();
              final content = contentCtrl.text.trim();
              if (topic.isNotEmpty && content.isNotEmpty) {
                setState(() {
                  _letters.add(
                    OpenWhenLetterModel(
                      id: 'let_${DateTime.now().millisecondsSinceEpoch}',
                      pairId: widget.appRepo.activePairId ?? 'p1',
                      senderId: 'me',
                      recipientId: 'partner',
                      topicLabel: topic,
                      letterText: content,
                      createdAt: DateTime.now(),
                    ),
                  );
                });
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
            ),
            child: Text(_isTamil ? 'சீல் வைத்து அனுப்பு' : 'Seal & Send'),
          ),
        ],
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
                            _isTamil ? '"Open When..." கடிதங்கள்' : '"Open When..." Letters',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'முன்கூட்டியே எழுதப்படும் உணர்வுபூர்வமான கடிதங்கள்' : 'Unwrap comfort when needed most',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_rounded, color: Colors.white, size: 28),
                      tooltip: 'Write Letter',
                      onPressed: _writeNewLetter,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _letters.length,
                  itemBuilder: (context, index) {
                    final letter = _letters[index];
                    final isForMe = letter.recipientId == 'me';

                    return TiltCard3D(
                      onTap: () => _openLetter(letter),
                      child: GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: letter.isOpened
                                    ? Colors.greenAccent.withOpacity(0.18)
                                    : tokens.primary.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                letter.isOpened ? Icons.drafts_rounded : Icons.mark_email_unread_rounded,
                                color: letter.isOpened ? Colors.greenAccent : tokens.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    letter.topicLabel,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isForMe
                                        ? (letter.isOpened ? (_isTamil ? 'திறக்கப்பட்டது 📖' : 'Opened 📖') : (_isTamil ? 'தட்டவும்: திறக்க தயார் 💌' : 'Tap to unwrap 💌'))
                                        : (_isTamil ? 'பார்ட்னருக்கு அனுப்பப்பட்டது 📤' : 'Written for partner 📤'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: letter.isOpened ? Colors.greenAccent : tokens.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
