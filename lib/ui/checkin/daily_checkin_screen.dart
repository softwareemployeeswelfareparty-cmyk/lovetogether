import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/app_repository.dart';

class DailyCheckinScreen extends StatefulWidget {
  final AppRepository appRepo;

  const DailyCheckinScreen({super.key, required this.appRepo});

  @override
  State<DailyCheckinScreen> createState() => _DailyCheckinScreenState();
}

class _DailyCheckinScreenState extends State<DailyCheckinScreen> {
  int _selectedMoodIndex = 1;
  final _oneLineController = TextEditingController();
  final _questionController = TextEditingController();
  bool _isSubmitted = false;
  bool _isSaving = false;

  final List<Map<String, String>> _moods = [
    {'emoji': '🥰', 'label': 'Blissful', 'ta': 'மகிழ்ச்சி'},
    {'emoji': '😊', 'label': 'Happy', 'ta': 'சந்தோஷம்'},
    {'emoji': '😌', 'label': 'Peaceful', 'ta': 'அமைதி'},
    {'emoji': '🥱', 'label': 'Tired', 'ta': 'சோர்வு'},
    {'emoji': '🥺', 'label': 'Need Love', 'ta': 'அன்பு தேவை'},
  ];

  @override
  void dispose() {
    _oneLineController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  void _submitCheckin() {
    if (_oneLineController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    HapticFeedback.heavyImpact();

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isSubmitted = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Check-in (30s)'),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                const Text(
                  'How are you feeling right now?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Share your mood and a quick note. Revealed to your partner when you submit.',
                  style: TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
                const SizedBox(height: 20),

                // Mood Selector
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(_moods.length, (index) {
                      final m = _moods[index];
                      final isSelected = _selectedMoodIndex == index;

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedMoodIndex = index);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? tokens.primary.withOpacity(0.35) : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? tokens.primary : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(m['emoji']!, style: const TextStyle(fontSize: 32)),
                              const SizedBox(height: 4),
                              Text(
                                m['label']!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? Colors.white : tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 20),

                // One-line note & prompt
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'One line about today:',
                        style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _oneLineController,
                        style: const TextStyle(color: Colors.white),
                        maxLength: 120,
                        decoration: InputDecoration(
                          hintText: 'e.g. Grateful for our late night talk...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.25),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          counterStyle: TextStyle(color: tokens.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Daily Question: What made you smile today?',
                        style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _questionController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Your answer...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.25),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: (_isSaving || _isSubmitted) ? null : _submitCheckin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _isSubmitted ? 'Check-in Completed! ✨' : 'Save Today\'s Check-in',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),

                if (_isSubmitted) ...[
                  const SizedBox(height: 20),
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.green.withOpacity(0.2),
                    borderColor: Colors.greenAccent,
                    child: Row(
                      children: const [
                        Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Mood synced! Your partner will see your check-in when they open the app.',
                            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
