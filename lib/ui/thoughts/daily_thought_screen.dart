import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/thought_entry_model.dart';
import '../../data/repositories/app_repository.dart';
import '../home/guest_banner.dart';

class DailyThoughtScreen extends StatefulWidget {
  final AppRepository appRepo;

  const DailyThoughtScreen({super.key, required this.appRepo});

  @override
  State<DailyThoughtScreen> createState() => _DailyThoughtScreenState();
}

class _DailyThoughtScreenState extends State<DailyThoughtScreen> {
  final _thoughtController = TextEditingController();
  List<ThoughtEntryModel> _thoughts = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadThoughts();
  }

  @override
  void dispose() {
    _thoughtController.dispose();
    super.dispose();
  }

  Future<void> _loadThoughts() async {
    setState(() => _isLoading = true);
    final list = await widget.appRepo.getDailyThoughts(DateTime.now());
    if (mounted) {
      setState(() {
        _thoughts = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitThought() async {
    final text = _thoughtController.text.trim();
    if (text.isEmpty) return;

    if (widget.appRepo.isGuest) {
      GuestBanner.showSignUpPrompt(context, onSignUp: () {
        Navigator.of(context).popUntil((r) => r.isFirst);
      });
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.lightImpact();

    await widget.appRepo.submitDailyThought(text, DateTime.now());
    _thoughtController.clear();
    await _loadThoughts();
    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final currentUserId = widget.appRepo.currentUserProfile?.id;
    final partner = widget.appRepo.activePairSpace?.partner;

    final myThought = _thoughts.where((t) => t.userId == currentUserId).firstOrNull;
    final partnerThought = _thoughts.where((t) => t.userId != currentUserId).firstOrNull;
    final bothSubmitted = myThought != null && partnerThought != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: tokens.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title Header
                  Text(
                    'Daily Private Thought',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Each person writes one thought every day. Both thoughts stay strictly hidden until BOTH have submitted!',
                    style: TextStyle(fontSize: 14, color: tokens.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 24),

                  // Status Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: bothSubmitted ? Colors.green.withOpacity(0.2) : Colors.amber.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: bothSubmitted ? Colors.greenAccent.withOpacity(0.4) : Colors.amber.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          bothSubmitted ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                          color: bothSubmitted ? Colors.greenAccent : Colors.amberAccent,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            bothSubmitted
                                ? 'Unlocked! Both submitted today\'s thoughts.'
                                : (myThought == null
                                    ? 'You have not submitted your thought yet.'
                                    : 'Submitted! Waiting for ${partner?.displayName ?? "partner"} to unlock.'),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // My Thought Box / Input
                  if (myThought == null) ...[
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'What is on your mind today?',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _thoughtController,
                            maxLines: 4,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Share a sweet thought, gratitude, or secret note...',
                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.25),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isSubmitting ? null : _submitThought,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: tokens.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white))
                                : const Text('Lock & Submit Thought', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Your Submitted Thought', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white70)),
                              const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 18),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            myThought.thoughtText,
                            style: const TextStyle(fontSize: 16, color: Colors.white, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Partner Thought Box (Revealed vs Locked)
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${partner?.displayName ?? "Partner"}\'s Thought',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        if (bothSubmitted) ...[
                          Text(
                            partnerThought.thoughtText,
                            style: const TextStyle(fontSize: 16, color: Colors.white, height: 1.4),
                          ),
                        ] else ...[
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                children: [
                                  Icon(Icons.lock_rounded, color: tokens.primary.withOpacity(0.6), size: 36),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Mystery Locked 🔒',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: tokens.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Will be revealed automatically once both of you submit!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, color: tokens.textSecondary.withOpacity(0.7)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
