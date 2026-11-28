import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../../data/models/motivation_model.dart';
import '../../data/repositories/app_repository.dart';

class MotivationScreen extends StatefulWidget {
  final AppRepository appRepo;

  const MotivationScreen({super.key, required this.appRepo});

  @override
  State<MotivationScreen> createState() => _MotivationScreenState();
}

class _MotivationScreenState extends State<MotivationScreen> {
  bool _isTamil = true;

  final List<EncouragementModel> _encouragements = [
    EncouragementModel(
      id: 'enc_1',
      pairType: 'love',
      textEn: 'True love is choosing each other even on the days that feel a little heavy. You are each other\'s peace.',
      textTa: 'காதல் என்பது கடினமான நாட்களிலும் ஒருவருக்கொருவர் துணையாக நிற்பது. நீங்கள் தான் உங்கள் துணையின் மனஅமைதி.',
    ),
    EncouragementModel(
      id: 'enc_2',
      pairType: 'love',
      textEn: 'A soft word and a warm hug can heal hours of exhaustion. Check on your person today.',
      textTa: 'ஒரு கனிவான வார்த்தையும் அரவணைப்பும் பல மணிநேர சோர்வை நீக்கும். உங்கள் அன்பிற்கு குரல் கொடுங்கள்.',
    ),
  ];

  final List<WinModel> _wins = [
    WinModel(
      id: 'w1',
      pairId: 'p1',
      userId: 'partner',
      title: 'Aced my team presentation at work! 🚀',
      cheersCount: 4,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    WinModel(
      id: 'w2',
      pairId: 'p1',
      userId: 'me',
      title: 'Completed 5-day morning workout streak 💪',
      cheersCount: 7,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  final List<BigDayCardModel> _bigDayCards = [
    BigDayCardModel(
      id: 'bd1',
      pairId: 'p1',
      senderId: 'me',
      eventTitle: 'Master’s Degree Final Defense 🎓',
      scheduledFor: DateTime.now().add(const Duration(days: 3)),
      allTheBestMsg: 'You have prepared tirelessly for this moment. Breathe deep and shine! All the very best!',
      proudOfYouMsg: 'You absolutely crushed it! Beyond proud of your brilliant dedication!',
    ),
  ];

  void _sendCheer(WinModel win) {
    HapticFeedback.heavyImpact();
    setState(() {
      final idx = _wins.indexOf(win);
      if (idx != -1) {
        _wins[idx] = win.copyWith(cheersCount: win.cheersCount + 1);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isTamil ? '🎉 பாராட்டு அனுப்பப்பட்டது! (Partner notified)' : '🎉 Cheer sent! Partner notified via push.'),
        backgroundColor: Colors.pinkAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _scheduleBigDayCard() {
    final titleCtrl = TextEditingController();
    final wishCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _isTamil ? 'முக்கிய நாள் வாழ்த்து அட்டை' : 'Schedule Big Day Card',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'நிகழ்வு (எ.கா: நேர்காணல், தேர்வு)' : 'Event (e.g. Job Interview, Exam)',
                hintStyle: const TextStyle(color: Colors.white38),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: wishCtrl,
              maxLines: 2,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? '"வெற்றி நிச்சயம்! All the best..."' : '"You will do great! All the best..."',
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
            onPressed: () {
              final title = titleCtrl.text.trim();
              if (title.isNotEmpty) {
                setState(() {
                  _bigDayCards.insert(
                    0,
                    BigDayCardModel(
                      id: 'bd_${DateTime.now().millisecondsSinceEpoch}',
                      pairId: widget.appRepo.activePairId ?? 'p1',
                      senderId: 'me',
                      eventTitle: title,
                      scheduledFor: DateTime.now().add(const Duration(days: 1)),
                      allTheBestMsg: wishCtrl.text.trim().isNotEmpty ? wishCtrl.text.trim() : 'All the best!',
                      proudOfYouMsg: 'So proud of you!',
                    ),
                  );
                });
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
            ),
            child: Text(_isTamil ? 'நேரம் ஒதுக்கு' : 'Schedule'),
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
                            _isTamil ? 'தினசரி ஊக்கம் & வெற்றிகள்' : 'Daily Motivation & Wins',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'மகிழ்ச்சி பகிர்வு & முக்கிய நாள் அட்டைகள்' : 'Celebrate wins & cheer each other',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    // Language Switcher
                    GestureDetector(
                      onTap: () => setState(() => _isTamil = !_isTamil),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: tokens.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Daily Encouragement Card
                      TiltCard3D(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [tokens.primary.withOpacity(0.4), tokens.secondary.withOpacity(0.2)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: tokens.primary.withOpacity(0.4)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('🌟', style: TextStyle(fontSize: 22)),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isTamil ? 'இன்றைய ஊக்க உரை' : 'Daily Encouragement',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _isTamil ? _encouragements.first.textTa : _encouragements.first.textEn,
                                style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.white, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Celebrate Wins Section
                      Text(
                        _isTamil ? 'வெற்றிகளைக் கொண்டாடுங்கள் (Wins)' : 'Celebrate Wins 🏆',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      ..._wins.map((win) => GlassCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                win.title,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _sendCheer(win),
                              icon: const Text('🎉', style: TextStyle(fontSize: 14)),
                              label: Text('${win.cheersCount}'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tokens.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 24),

                      // Big Day Cards Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isTamil ? 'முக்கிய நாள் வாழ்த்து அட்டைகள்' : 'Big Day Cards 💌',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          TextButton(
                            onPressed: _scheduleBigDayCard,
                            child: Text(_isTamil ? '+ அட்டையை திட்டமிடு' : '+ Schedule Card', style: TextStyle(color: tokens.primary)),
                          ),
                        ],
                      ),
                      ..._bigDayCards.map((card) => GlassCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  card.eventTitle,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    card.scheduledFor.toIso8601String().split('T').first,
                                    style: const TextStyle(fontSize: 11, color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '"${card.allTheBestMsg}"',
                              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),

              // Bottom Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'motivation'),
            ],
          ),
        ),
      ),
    );
  }
}
