import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/app_repository.dart';

class FocusTogetherScreen extends StatefulWidget {
  final AppRepository appRepo;

  const FocusTogetherScreen({super.key, required this.appRepo});

  @override
  State<FocusTogetherScreen> createState() => _FocusTogetherScreenState();
}

class _FocusTogetherScreenState extends State<FocusTogetherScreen> {
  int _totalSeconds = 25 * 60;
  int _secondsRemaining = 25 * 60;
  bool _isRunning = false;
  Timer? _timer;
  String _selectedAmbient = 'Rain 🌧️';

  final List<String> _ambients = ['Rain 🌧️', 'Waves 🌊', 'Cafe ☕', 'Silent 🤫'];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    HapticFeedback.heavyImpact();
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          _timer?.cancel();
          setState(() => _isRunning = false);
          _onComplete();
        }
      });
    }
  }

  void _resetTimer(int minutes) {
    HapticFeedback.lightImpact();
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _totalSeconds = minutes * 60;
      _secondsRemaining = minutes * 60;
    });
  }

  void _onComplete() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C0924),
        title: const Text('Focus Session Finished! 🎉', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Awesome work! You both completed your synchronized focus session together.',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Share.share('Just finished a 25-minute synced Pomodoro session together on Love app! 🎧💻');
            },
            child: const Text('Share Milestone'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final progress = (_totalSeconds - _secondsRemaining) / _totalSeconds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Together 🎧'),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Partner Active Status
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRunning ? Colors.greenAccent : Colors.amberAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _isRunning
                              ? 'Synced: Both of you are currently in deep focus'
                              : 'Ready to study/work together. Tap start when ready!',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Center Timer Clock
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation<Color>(tokens.primary),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(_secondsRemaining),
                              style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isRunning ? 'FOCUS MODE' : 'PAUSED',
                              style: TextStyle(
                                fontSize: 13,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                                color: _isRunning ? tokens.accent : Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Duration Selector Chips
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [15, 25, 45].map((mins) {
                    final isSel = _totalSeconds == mins * 60;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: ChoiceChip(
                        label: Text('$mins min'),
                        selected: isSel,
                        selectedColor: tokens.primary,
                        onSelected: (_) => _resetTimer(mins),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Ambient Sound Dropdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.music_note_rounded, size: 16, color: Colors.white70),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _selectedAmbient,
                      dropdownColor: const Color(0xFF1B0B1D),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      underline: const SizedBox.shrink(),
                      items: _ambients.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedAmbient = val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Start / Pause Button
                ElevatedButton.icon(
                  onPressed: _toggleTimer,
                  icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
                  label: Text(_isRunning ? 'Pause Focus' : 'Start Focus Together', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
