import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/app_repository.dart';

class SafeStatusScreen extends StatefulWidget {
  final AppRepository appRepo;

  const SafeStatusScreen({super.key, required this.appRepo});

  @override
  State<SafeStatusScreen> createState() => _SafeStatusScreenState();
}

class _SafeStatusScreenState extends State<SafeStatusScreen> {
  String? _currentStatus; // 'leaving', 'reached'
  final _noteController = TextEditingController();
  bool _masterSwitch = true;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _triggerStatus(String status) {
    if (!_masterSwitch) return;
    HapticFeedback.heavyImpact();
    setState(() => _currentStatus = status);

    final note = _noteController.text.trim();
    final msg = status == 'leaving'
        ? '✈️ Status Sent: "I\'m leaving" ${note.isNotEmpty ? "($note)" : ""}'
        : '🏡 Status Sent: "I reached safely!" ${note.isNotEmpty ? "($note)" : ""}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: status == 'reached' ? Colors.green : const Color(0xFF6C5CE7),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safe Status Check-in'),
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
                // Info Card
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tokens.primary.withOpacity(0.3),
                        ),
                        child: const Icon(Icons.shield_outlined, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Privacy-First Safety', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                            SizedBox(height: 4),
                            Text(
                              'Manual one-tap updates only. Zero GPS tracking, zero background location.',
                              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Note input
                TextField(
                  controller: _noteController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Optional note: "Boarded bus", "Walking home"...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 20),

                // Two Big Buttons: Leaving & Reached
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _triggerStatus('leaving'),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          backgroundColor: _currentStatus == 'leaving' ? Colors.orange.withOpacity(0.3) : Colors.white.withOpacity(0.05),
                          borderColor: _currentStatus == 'leaving' ? Colors.orangeAccent : Colors.white12,
                          borderWidth: _currentStatus == 'leaving' ? 2 : 1,
                          child: Column(
                            children: const [
                              Icon(Icons.directions_walk_rounded, color: Colors.orangeAccent, size: 40),
                              SizedBox(height: 12),
                              Text('I\'m Leaving', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white)),
                              SizedBox(height: 4),
                              Text('Tap to notify partner', style: TextStyle(fontSize: 11, color: Colors.white60)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _triggerStatus('reached'),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          backgroundColor: _currentStatus == 'reached' ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.05),
                          borderColor: _currentStatus == 'reached' ? Colors.greenAccent : Colors.white12,
                          borderWidth: _currentStatus == 'reached' ? 2 : 1,
                          child: Column(
                            children: const [
                              Icon(Icons.home_rounded, color: Colors.greenAccent, size: 40),
                              SizedBox(height: 12),
                              Text('Reached Safely', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white)),
                              SizedBox(height: 4),
                              Text('Sends arrival notice', style: TextStyle(fontSize: 11, color: Colors.white60)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Master Toggle
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Enable Safe Status Alerts', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      Switch(
                        value: _masterSwitch,
                        activeColor: tokens.primary,
                        onChanged: (val) {
                          HapticFeedback.lightImpact();
                          setState(() => _masterSwitch = val);
                        },
                      ),
                    ],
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
