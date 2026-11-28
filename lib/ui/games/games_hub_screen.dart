import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/models/game_model.dart';
import '../../data/seed/games_seed_data.dart';

class GamesHubScreen extends StatefulWidget {
  final PairType initialType;

  const GamesHubScreen({super.key, this.initialType = PairType.love});

  @override
  State<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends State<GamesHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // FLAMES State
  final _flamesName1 = TextEditingController();
  final _flamesName2 = TextEditingController();
  FlamesOutcome? _flamesResult;

  // Truth or Dare State
  int _todIndex = 0;
  String _todSpice = 'soft';
  bool _is18PlusVerified = false;

  // Love Calculator State
  final _calcName1 = TextEditingController();
  final _calcName2 = TextEditingController();
  int? _lovePercentage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _flamesName1.dispose();
    _flamesName2.dispose();
    _calcName1.dispose();
    _calcName2.dispose();
    super.dispose();
  }

  void _runFlames() {
    final n1 = _flamesName1.text.trim();
    final n2 = _flamesName2.text.trim();
    if (n1.isEmpty || n2.isEmpty) return;

    HapticFeedback.heavyImpact();
    setState(() {
      _flamesResult = FlamesGame.calculate(n1, n2);
    });
  }

  void _calculateLoveScore() {
    final n1 = _calcName1.text.trim();
    final n2 = _calcName2.text.trim();
    if (n1.isEmpty || n2.isEmpty) return;

    HapticFeedback.heavyImpact();
    final int hash = (n1.toLowerCase().codeUnits.fold<int>(0, (int a, int b) => a + b) +
            n2.toLowerCase().codeUnits.fold<int>(0, (int a, int b) => a + b)) %
        31;
    setState(() {
      _lovePercentage = 70 + hash; // 70% to 100%
    });
  }

  void _shareResult(String title, String result) {
    Share.share('$title: $result • Played on Love & Friends app!');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.initialType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Games & Tests Hub'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: tokens.primary,
          tabs: const [
            Tab(text: 'FLAMES 🔥'),
            Tab(text: 'Truth or Dare 🎭'),
            Tab(text: 'Love Test 💖'),
            Tab(text: 'Starters 💬'),
          ],
        ),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.initialType,
        child: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildFlamesTab(tokens),
              _buildTruthOrDareTab(tokens),
              _buildLoveTestTab(tokens),
              _buildStartersTab(tokens),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlamesTab(AppThemeTokens tokens) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Classic F-L-A-M-E-S',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 6),
          const Text(
            'Friends • Love • Affection • Marriage • Enemies • Siblings',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _flamesName1,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'First Name',
                    labelStyle: TextStyle(color: tokens.textSecondary),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _flamesName2,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Second Name',
                    labelStyle: TextStyle(color: tokens.textSecondary),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _runFlames,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Calculate FLAMES', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ],
            ),
          ),
          if (_flamesResult != null) ...[
            const SizedBox(height: 24),
            TiltCard3D(
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                backgroundColor: tokens.primary.withOpacity(0.2),
                borderColor: tokens.primary,
                borderWidth: 2,
                child: Column(
                  children: [
                    const Text('RESULT', style: TextStyle(letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white70)),
                    const SizedBox(height: 10),
                    Text(
                      FlamesGame.labels[_flamesResult] ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _shareResult('FLAMES Match', FlamesGame.labels[_flamesResult] ?? ''),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Share Result Card'),
                      style: ElevatedButton.styleFrom(backgroundColor: tokens.secondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTruthOrDareTab(AppThemeTokens tokens) {
    final filtered = GamesSeedData.prompts.where((p) {
      if (_todSpice == 'bold' && !_is18PlusVerified) return false;
      return p.spiceLevel == _todSpice;
    }).toList();

    final current = filtered.isNotEmpty ? filtered[_todIndex % filtered.length] : null;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Spice Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['soft', 'medium', 'bold'].map((spice) {
              final isSel = _todSpice == spice;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(spice.toUpperCase()),
                  selected: isSel,
                  selectedColor: tokens.primary,
                  onSelected: (_) {
                    if (spice == 'bold' && !_is18PlusVerified) {
                      _show18GateDialog();
                    } else {
                      setState(() => _todSpice = spice);
                    }
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: current == null
                ? const Center(child: Text('No prompts for this level', style: TextStyle(color: Colors.white)))
                : TiltCard3D(
                    child: GlassCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: current.isTruth ? Colors.blueAccent : Colors.orangeAccent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              current.isTruth ? 'TRUTH' : 'DARE',
                              style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            current.textEn,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, height: 1.35),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            current.textTa,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: tokens.textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _todIndex++);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Skip / Pass'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    setState(() => _todIndex++);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Next Prompt 🎲', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _show18GateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C0924),
        title: const Text('18+ Age Verification', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Bold prompts contain mature romantic themes suitable for adults (18+) only. Are you 18 or older?',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _is18PlusVerified = true;
                _todSpice = 'bold';
              });
            },
            child: const Text('I am 18+'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoveTestTab(AppThemeTokens tokens) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Fun Love Calculator', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          const Text('For entertainment purposes only! ✨', style: TextStyle(fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _calcName1,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Your Name', filled: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _calcName2,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Partner / Crush Name', filled: true),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _calculateLoveScore,
                  style: ElevatedButton.styleFrom(backgroundColor: tokens.primary, minimumSize: const Size.fromHeight(50)),
                  child: const Text('Check Compatibility %', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          if (_lovePercentage != null) ...[
            const SizedBox(height: 24),
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text('$_lovePercentage%', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, color: Colors.pinkAccent)),
                  const Text('Cosmic Compatibility Score', style: TextStyle(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () => _shareResult('Love Match', '$_lovePercentage% Compatibility!'),
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('Share Love Card'),
                    style: ElevatedButton.styleFrom(backgroundColor: tokens.primary),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStartersTab(AppThemeTokens tokens) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: GamesSeedData.conversationStarters.length,
      itemBuilder: (ctx, i) {
        final st = GamesSeedData.conversationStarters[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          child: GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tokens.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(st['cat']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(height: 10),
                Text(st['q_en']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                Text(st['q_ta']!, style: TextStyle(fontSize: 13, color: tokens.textSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }
}
