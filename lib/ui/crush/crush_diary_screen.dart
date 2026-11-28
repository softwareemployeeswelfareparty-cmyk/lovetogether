import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/crush_diary_model.dart';

class CrushDiaryScreen extends StatefulWidget {
  const CrushDiaryScreen({super.key});

  @override
  State<CrushDiaryScreen> createState() => _CrushDiaryScreenState();
}

class _CrushDiaryScreenState extends State<CrushDiaryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<CrushEntryModel> _entries = [
    CrushEntryModel(
      id: 'crush_1',
      userId: 'user_1',
      note: 'They smiled at me across the hallway today. My heart did a full backflip.',
      mood: '🥰',
      songTitle: 'Enchanted',
      songArtist: 'Taylor Swift',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    CrushEntryModel(
      id: 'crush_2',
      userId: 'user_1',
      note: 'We listened to the same acoustic track. Felt like time stood still for a second.',
      mood: '✨',
      songTitle: 'Golden Hour',
      songArtist: 'JVKE',
      createdAt: DateTime.now(),
    ),
  ];

  final List<CourageStepModel> _courageSteps = [
    const CourageStepModel(stepNumber: 1, title: 'Say a warm good morning', description: 'Smile and make quick eye contact.', isCompleted: true),
    const CourageStepModel(stepNumber: 2, title: 'Ask about their weekend', description: 'Show genuine interest in what they did.', isCompleted: true),
    const CourageStepModel(stepNumber: 3, title: 'Share a funny meme or joke', description: 'Test what kind of humor they like.', isCompleted: false),
    const CourageStepModel(stepNumber: 4, title: 'Recommend a favorite song', description: 'Share a track that carries good vibes.', isCompleted: false),
    const CourageStepModel(stepNumber: 5, title: 'Compliment something unique', description: 'Their voice, enthusiasm, or jacket.', isCompleted: false),
  ];

  final _noteController = TextEditingController();
  final _draftController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _noteController.dispose();
    _draftController.dispose();
    super.dispose();
  }

  void _addEntry() {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();
    setState(() {
      _entries.insert(
        0,
        CrushEntryModel(
          id: 'crush_${DateTime.now().millisecondsSinceEpoch}',
          userId: 'user_1',
          note: text,
          mood: '💖',
          createdAt: DateTime.now(),
        ),
      );
      _noteController.clear();
    });
    Navigator.of(context).pop();
  }

  void _showAddModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B1429),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('New Secret Moment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'What happened? How did you feel?',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true,
                fillColor: Colors.black.withOpacity(0.3),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addEntry,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA29BFE)),
              child: const Text('Save to Private Diary', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tokens = AppThemeTokens.crush;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crush Diary & Moments'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: tokens.primary,
          tabs: const [
            Tab(text: 'Moments 📖'),
            Tab(text: 'Courage 🪜'),
            Tab(text: 'Draft Box ✍️'),
          ],
        ),
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddModal,
        backgroundColor: tokens.primary,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: AnimatedMeshGradientBackground(
        pairType: PairType.crush,
        child: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMomentsTab(tokens),
              _buildCourageTab(tokens),
              _buildDraftBoxTab(tokens),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMomentsTab(AppThemeTokens tokens) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _entries.length,
      itemBuilder: (ctx, i) {
        final e = _entries[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          child: GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.mood, style: const TextStyle(fontSize: 22)),
                    Text(
                      '${e.createdAt.day}/${e.createdAt.month}/${e.createdAt.year}',
                      style: TextStyle(color: tokens.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  e.note,
                  style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.35),
                ),
                if (e.songTitle != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.music_note_rounded, size: 16, color: Color(0xFFE056FD)),
                      const SizedBox(width: 6),
                      Text(
                        '${e.songTitle} • ${e.songArtist}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFE5DEFF)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCourageTab(AppThemeTokens tokens) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _courageSteps.length,
      itemBuilder: (ctx, i) {
        final s = _courageSteps[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Checkbox(
                  value: s.isCompleted,
                  activeColor: tokens.primary,
                  onChanged: (val) {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _courageSteps[i] = s.copyWith(isCompleted: val ?? false);
                    });
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step ${s.stepNumber}: ${s.title}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          decoration: s.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.description,
                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDraftBoxTab(AppThemeTokens tokens) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Unsent Draft Box', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 6),
          const Text(
            'Write whatever you wish you could say. It stays safely on your device.',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _draftController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Dear you, today I wanted to tell you...',
                    filled: true,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved to your private draft box ✨')),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: tokens.primary),
                  child: const Text('Save Draft Privately', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
