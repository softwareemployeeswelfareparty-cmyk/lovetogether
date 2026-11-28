import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../../data/models/dream_model.dart';
import '../../data/repositories/app_repository.dart';

class VisionBoardScreen extends StatefulWidget {
  final AppRepository appRepo;

  const VisionBoardScreen({super.key, required this.appRepo});

  @override
  State<VisionBoardScreen> createState() => _VisionBoardScreenState();
}

class _VisionBoardScreenState extends State<VisionBoardScreen> {
  bool _isTamil = true;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All', 'Home', 'Travel', 'Career', 'Family', 'Wedding', 'Money', 'Fitness', 'Custom'
  ];

  final List<DreamModel> _dreams = [
    DreamModel(
      id: 'd1',
      pairId: 'p1',
      creatorId: 'me',
      title: 'Our Cozy Seaside Cottage 🏡',
      category: 'Home',
      targetDate: DateTime.now().add(const Duration(days: 365 * 2)),
      isDreamOfMonth: true,
      steps: [
        DreamStepModel(id: 's1', dreamId: 'd1', pairId: 'p1', stepTitle: 'Save initial 20% downpayment fund', isTicked: true),
        DreamStepModel(id: 's2', dreamId: 'd1', pairId: 'p1', stepTitle: 'Shortlist 3 seaside towns to visit', isTicked: true),
        DreamStepModel(id: 's3', dreamId: 'd1', pairId: 'p1', stepTitle: 'Hire an interior architect for cozy sketches', isTicked: false),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    ),
    DreamModel(
      id: 'd2',
      pairId: 'p1',
      creatorId: 'partner',
      title: 'Northern Lights in Norway 🌌',
      category: 'Travel',
      targetDate: DateTime.now().add(const Duration(days: 300)),
      steps: [
        DreamStepModel(id: 's4', dreamId: 'd2', pairId: 'p1', stepTitle: 'Apply for Schengen Visa', isTicked: false),
        DreamStepModel(id: 's5', dreamId: 'd2', pairId: 'p1', stepTitle: 'Book glass igloo stay in Tromsø', isTicked: false),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];

  void _toggleStep(DreamModel dream, DreamStepModel step) {
    HapticFeedback.lightImpact();
    setState(() {
      final dIdx = _dreams.indexOf(dream);
      if (dIdx != -1) {
        final updatedSteps = dream.steps.map((s) {
          if (s.id == step.id) {
            return s.copyWith(isTicked: !s.isTicked, tickedBy: 'me', tickedAt: DateTime.now());
          }
          return s;
        }).toList();

        final allTicked = updatedSteps.every((s) => s.isTicked);
        _dreams[dIdx] = dream.copyWith(steps: updatedSteps, isCompleted: allTicked);

        if (allTicked) {
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isTamil ? 'கனவு நிறைவேறியது! வாழ்த்துகள்! 🌟' : 'Dream Milestone Achieved! Congratulations! 🌟'),
              backgroundColor: Colors.amber[800],
            ),
          );
        }
      }
    });
  }

  void _shareDreamCard(DreamModel dream) {
    final text = 'Shared Dream on Love App ✨\n'
        '"${dream.title}"\n'
        'Category: ${dream.category}\n'
        'Progress: ${(dream.progress * 100).toInt()}%\n'
        'Target: ${dream.targetDate?.toIso8601String().split('T').first ?? 'Ongoing'}\n\n'
        'Building our future together ❤️';
    Share.share(text);
  }

  void _addNewDream() {
    final titleCtrl = TextEditingController();
    String category = 'Home';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1428),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            _isTamil ? 'புதிய பகிரப்பட்ட கனவு' : 'New Shared Dream',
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
                  hintText: _isTamil ? 'கனவின் தலைப்பு...' : 'Dream title...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                dropdownColor: const Color(0xFF1E1428),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['Home', 'Travel', 'Career', 'Family', 'Wedding', 'Money', 'Fitness', 'Custom']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => category = val);
                },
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
                    _dreams.insert(
                      0,
                      DreamModel(
                        id: 'd_${DateTime.now().millisecondsSinceEpoch}',
                        pairId: widget.appRepo.activePairId ?? 'p1',
                        creatorId: 'me',
                        title: title,
                        category: category,
                        steps: [
                          DreamStepModel(id: 'st_1', dreamId: 'd', pairId: 'p1', stepTitle: 'First shared step towards $title'),
                        ],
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
              child: Text(_isTamil ? 'சேர்' : 'Add Dream'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    final filteredDreams = _selectedCategory == 'All'
        ? _dreams
        : _dreams.where((d) => d.category == _selectedCategory).toList();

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
                            _isTamil ? 'எதிர்கால கனவுகள் & விஷன் போர்டு' : 'Future Dreams & Vision Board',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'இருவரும் இணைந்து சாதிக்க வேண்டிய இலக்குகள்' : 'Shared goals, steps & progress rings',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_rounded, color: Colors.white, size: 28),
                      tooltip: 'Add Dream',
                      onPressed: _addNewDream,
                    ),
                  ],
                ),
              ),

              // Categories Horizontal Scroll
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSel = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSel,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                        selectedColor: tokens.primary.withOpacity(0.4),
                        backgroundColor: Colors.white.withOpacity(0.06),
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : Colors.white70,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Dreams List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredDreams.length,
                  itemBuilder: (context, index) {
                    final dream = filteredDreams[index];

                    return TiltCard3D(
                      child: GlassCard(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Progress Ring
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      value: dream.progress,
                                      backgroundColor: Colors.white12,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        dream.isCompleted ? Colors.greenAccent : tokens.primary,
                                      ),
                                      strokeWidth: 5,
                                    ),
                                    Text(
                                      '${(dream.progress * 100).toInt()}%',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (dream.isDreamOfMonth)
                                        Container(
                                          margin: const EdgeInsets.only(bottom: 4),
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            _isTamil ? '⭐ மாதத்தின் கனவு' : '⭐ Dream of the Month',
                                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber),
                                          ),
                                        ),
                                      Text(
                                        dream.title,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Category: ${dream.category}',
                                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share_rounded, size: 20, color: Colors.white60),
                                  onPressed: () => _shareDreamCard(dream),
                                ),
                              ],
                            ),
                            const Divider(color: Colors.white12, height: 24),

                            // Interactive Steps
                            ...dream.steps.map((step) => CheckboxListTile(
                              value: step.isTicked,
                              onChanged: (_) => _toggleStep(dream, step),
                              activeColor: tokens.primary,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                step.stepTitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: step.isTicked ? Colors.white54 : Colors.white,
                                  decoration: step.isTicked ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'vision_board'),
            ],
          ),
        ),
      ),
    );
  }
}
