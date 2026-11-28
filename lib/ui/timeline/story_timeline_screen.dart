import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../../data/models/timeline_model.dart';
import '../../data/repositories/app_repository.dart';

class StoryTimelineScreen extends StatefulWidget {
  final AppRepository appRepo;

  const StoryTimelineScreen({super.key, required this.appRepo});

  @override
  State<StoryTimelineScreen> createState() => _StoryTimelineScreenState();
}

class _StoryTimelineScreenState extends State<StoryTimelineScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isTamil = true;

  final List<StoryMilestoneModel> _milestones = [
    StoryMilestoneModel(
      id: 'm1',
      pairId: 'p1',
      title: 'First Meaningful Conversation',
      milestoneDate: DateTime.now().subtract(const Duration(days: 90)),
      category: 'first_meet',
      description: 'The late evening we talked about our dreams until 2 AM without noticing the time fly.',
      emoji: '✨',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    StoryMilestoneModel(
      id: 'm2',
      pairId: 'p1',
      title: 'Our First Coffee Date ☕',
      milestoneDate: DateTime.now().subtract(const Duration(days: 60)),
      category: 'first_date',
      description: 'At the corner bakery. You spilled half your latte and we laughed for 20 minutes straight.',
      emoji: '☕',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    StoryMilestoneModel(
      id: 'm3',
      pairId: 'p1',
      title: '30-Day Check-in Streak! 🔥',
      milestoneDate: DateTime.now().subtract(const Duration(days: 15)),
      category: 'streak_milestone',
      description: 'Reached 30 consecutive days of thoughtful check-ins and shared pet nourishment.',
      emoji: '🔥',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  final List<MeetupModel> _meetups = [
    MeetupModel(
      id: 'meet_1',
      pairId: 'p1',
      creatorId: 'me',
      meetDate: DateTime.now().subtract(const Duration(days: 6)),
      locationNote: 'Marina Beach Sunset Trail',
      note: 'Watched the sunset together with roasted corn and cold coffee.',
      mood: 'Peaceful 🌅',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    MeetupModel(
      id: 'meet_2',
      pairId: 'p1',
      creatorId: 'partner',
      meetDate: DateTime.now().subtract(const Duration(days: 28)),
      locationNote: 'City Botanical Gardens',
      note: 'Walked through the orchid greenhouse and picked names for our dream travel list.',
      mood: 'Joyful 🌸',
      createdAt: DateTime.now().subtract(const Duration(days: 28)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addMeetup() {
    final locationCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _isTamil ? 'புதிய சந்திப்பு பதிவு ("We Met")' : 'Log a Meet-up ("We Met")',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: locationCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'சந்திப்பு இடம் (எ.கா: மெரினா பீச்)' : 'Location (e.g. Hilltop Cafe)',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                hintText: _isTamil ? 'அழகான நினைவுகள்...' : 'Special moments & memories...',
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
              final loc = locationCtrl.text.trim();
              if (loc.isNotEmpty) {
                setState(() {
                  _meetups.insert(
                    0,
                    MeetupModel(
                      id: 'meet_${DateTime.now().millisecondsSinceEpoch}',
                      pairId: widget.appRepo.activePairId ?? 'p1',
                      creatorId: 'me',
                      meetDate: DateTime.now(),
                      locationNote: loc,
                      note: noteCtrl.text.trim(),
                      mood: 'Wonderful ✨',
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
            child: Text(_isTamil ? 'பதிவு செய்' : 'Save Meetup'),
          ),
        ],
      ),
    );
  }

  void _shareMemoryBookCard() {
    final streak = widget.appRepo.activePairSpace?.currentStreak ?? 14;
    final text = 'Our Shared Journey ✨\n'
        '• Total Meet-ups: ${_meetups.length}\n'
        '• Current Habit Streak: $streak Days\n'
        '• Story Milestones: ${_milestones.length}\n\n'
        'Built with Love & Friends App ❤️';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final daysSinceLastMeet = _meetups.isNotEmpty
        ? DateTime.now().difference(_meetups.first.meetDate).inDays
        : 0;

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
                            _isTamil ? 'நமது கதை & சந்திப்புகள்' : 'Our Story & Timeline',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'சந்திப்பு பதிவு, மைல்ஸ்டோன்கள் & நினைவுகள்' : 'Meetup Log, Milestones & Memory Book',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                      tooltip: 'Share Card',
                      onPressed: _shareMemoryBookCard,
                    ),
                  ],
                ),
              ),

              // Stats Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text('${_meetups.length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text(_isTamil ? 'மொத்த சந்திப்புகள்' : 'Total Meetups', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text('$daysSinceLastMeet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: tokens.primary)),
                            Text(_isTamil ? 'நாட்களுக்கு முன்' : 'Days Since Last', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: tokens.primary,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(text: _isTamil ? 'மைல்ஸ்டோன்கள்' : 'Timeline'),
                  Tab(text: _isTamil ? 'சந்திப்பு பதிவு' : 'Meetups'),
                  Tab(text: _isTamil ? 'நினைவு புத்தகம்' : 'Memory Book'),
                ],
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Timeline Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _milestones.length,
                      itemBuilder: (context, index) {
                        final m = _milestones[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: tokens.primary.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: tokens.primary),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(m.emoji, style: const TextStyle(fontSize: 18)),
                                ),
                                if (index < _milestones.length - 1)
                                  Container(width: 2, height: 60, color: Colors.white24),
                              ],
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: GlassCard(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      m.milestoneDate.toIso8601String().split('T').first,
                                      style: TextStyle(fontSize: 11, color: tokens.textSecondary, fontWeight: FontWeight.bold),
                                    ),
                                    if (m.description != null) ...[
                                      const SizedBox(height: 6),
                                      Text(m.description!, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    // Meetups Tab
                    Scaffold(
                      backgroundColor: Colors.transparent,
                      floatingActionButton: FloatingActionButton.extended(
                        onPressed: _addMeetup,
                        backgroundColor: tokens.primary,
                        icon: const Icon(Icons.add_location_alt_rounded),
                        label: Text(_isTamil ? 'சந்திப்பு பதிவு' : 'Log Meetup'),
                      ),
                      body: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _meetups.length,
                        itemBuilder: (context, index) {
                          final meet = _meetups[index];
                          return TiltCard3D(
                            child: GlassCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        meet.locationNote,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                                      ),
                                      Text(
                                        meet.mood ?? '✨',
                                        style: const TextStyle(fontSize: 13, color: Colors.amber),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    meet.meetDate.toIso8601String().split('T').first,
                                    style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                                  ),
                                  if (meet.note != null) ...[
                                    const SizedBox(height: 8),
                                    Text(meet.note!, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Memory Book Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          TiltCard3D(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [tokens.primary.withOpacity(0.4), tokens.secondary.withOpacity(0.3)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: tokens.primary.withOpacity(0.5)),
                              ),
                              child: Column(
                                children: [
                                  const Text('📖', style: TextStyle(fontSize: 48)),
                                  const SizedBox(height: 12),
                                  Text(
                                    _isTamil ? 'நமது வருடாந்திர நினைவு புத்தகம்' : 'Our Annual Memory Book',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _isTamil ? 'முக்கிய நிகழ்வுகள் & புகைப்படங்களின் தொகுப்பு' : 'Generated yearly & on anniversaries',
                                    style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _shareMemoryBookCard,
                                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                                    label: Text(_isTamil ? 'PDF & கார்டாக ஏற்றுமதி செய்' : 'Export PDF & Share Card'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: tokens.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'story_timeline'),
            ],
          ),
        ),
      ),
    );
  }
}
