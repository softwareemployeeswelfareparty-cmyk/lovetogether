import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/ad_banner_widget.dart';
import '../../data/models/goal_habit_model.dart';
import '../../data/repositories/app_repository.dart';

class SharedGoalsHabitsScreen extends StatefulWidget {
  final AppRepository appRepo;

  const SharedGoalsHabitsScreen({super.key, required this.appRepo});

  @override
  State<SharedGoalsHabitsScreen> createState() => _SharedGoalsHabitsScreenState();
}

class _SharedGoalsHabitsScreenState extends State<SharedGoalsHabitsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isTamil = true;

  final List<HabitModel> _habits = [
    HabitModel(id: 'h1', pairId: 'p1', habitName: 'Daily 2L Water 💧', emoji: '💧', pairHabitStreak: 12, isDoneByMeToday: true, isDoneByPartnerToday: true),
    HabitModel(id: 'h2', pairId: 'p1', habitName: 'Morning 20m Walk / Gym 🏃', emoji: '🏃', pairHabitStreak: 5, isDoneByMeToday: true, isDoneByPartnerToday: false),
    HabitModel(id: 'h3', pairId: 'p1', habitName: 'Reading 15 Minutes 📚', emoji: '📚', pairHabitStreak: 8, isDoneByMeToday: false, isDoneByPartnerToday: true),
  ];

  final List<MoneyGoalModel> _moneyGoals = [
    MoneyGoalModel(id: 'mg1', pairId: 'p1', title: 'Ooty Roadtrip Fund 🚗', targetAmount: 25000, currentAmount: 16500),
    MoneyGoalModel(id: 'mg2', pairId: 'p1', title: 'Anniversary Dinner & Gift 🎁', targetAmount: 8000, currentAmount: 5200),
  ];

  final List<TravelWishlistModel> _travelPlaces = [
    TravelWishlistModel(id: 't1', pairId: 'p1', destination: 'Munnar Tea Hills', country: 'Kerala, India', targetSeason: 'Winter ❄️', isVisited: false),
    TravelWishlistModel(id: 't2', pairId: 'p1', destination: 'Santorini Sunset', country: 'Greece', targetSeason: 'Autumn 🍂', isVisited: false),
    TravelWishlistModel(id: 't3', pairId: 'p1', destination: 'Gokarna Beach Trail', country: 'Karnataka, India', targetSeason: 'Summer ☀️', isVisited: true),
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

  void _toggleMyHabit(HabitModel habit) {
    HapticFeedback.lightImpact();
    setState(() {
      final idx = _habits.indexOf(habit);
      if (idx != -1) {
        final newMeStatus = !habit.isDoneByMeToday;
        final bothDone = newMeStatus && habit.isDoneByPartnerToday;
        _habits[idx] = habit.copyWith(
          isDoneByMeToday: newMeStatus,
          pairHabitStreak: bothDone ? habit.pairHabitStreak + 1 : habit.pairHabitStreak,
        );
      }
    });
  }

  void _contributeToMoneyGoal(MoneyGoalModel goal) {
    final amountCtrl = TextEditingController(text: '500');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1428),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _isTamil ? 'சேமிப்பு தொகை சேர்க்க' : 'Add to Savings Fund',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isTamil ? 'கையேடு சேமிப்பு கண்காணிப்பு (வங்கி இணைப்பு இல்லை):' : 'Manual savings target tracker (No bank connection):',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                prefixText: '₹ ',
                prefixStyle: const TextStyle(color: Colors.greenAccent),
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
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt > 0) {
                setState(() {
                  final idx = _moneyGoals.indexOf(goal);
                  if (idx != -1) {
                    _moneyGoals[idx] = MoneyGoalModel(
                      id: goal.id,
                      pairId: goal.pairId,
                      title: goal.title,
                      targetAmount: goal.targetAmount,
                      currentAmount: (goal.currentAmount + amt).clamp(0, goal.targetAmount),
                    );
                  }
                });
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
            ),
            child: Text(_isTamil ? 'சேமி' : 'Save Contribution'),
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
                            _isTamil ? 'பகிரப்பட்ட பழக்கங்கள் & நிதி' : 'Habits & Shared Goals',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _isTamil ? 'தினசரி பழக்கங்கள், சேமிப்பு & பயண பட்டியல்' : 'Pair habits, manual savings & travel wishlist',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tab Bar
              TabBar(
                controller: _tabController,
                indicatorColor: tokens.primary,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(text: _isTamil ? 'பழக்கங்கள்' : 'Habits'),
                  Tab(text: _isTamil ? 'சேமிப்பு நிதி' : 'Money Goals'),
                  Tab(text: _isTamil ? 'பயண விருப்பம்' : 'Travel Wishlist'),
                ],
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Habits Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _habits.length,
                      itemBuilder: (context, index) {
                        final h = _habits[index];
                        return TiltCard3D(
                          child: GlassCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text(h.emoji, style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.habitName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Streak: ${h.pairHabitStreak} Days • Partner: ${h.isDoneByPartnerToday ? "✅ Done" : "⏳ Pending"}',
                                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    h.isDoneByMeToday ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                    color: h.isDoneByMeToday ? Colors.greenAccent : Colors.white38,
                                    size: 28,
                                  ),
                                  onPressed: () => _toggleMyHabit(h),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Money Goals Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _moneyGoals.length,
                      itemBuilder: (context, index) {
                        final mg = _moneyGoals[index];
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
                                    Text(mg.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                                    Text('₹${mg.currentAmount.toInt()} / ₹${mg.targetAmount.toInt()}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: mg.progress,
                                    minHeight: 8,
                                    backgroundColor: Colors.white12,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => _contributeToMoneyGoal(mg),
                                    icon: const Icon(Icons.add_rounded, size: 16),
                                    label: Text(_isTamil ? 'சேர்க்க' : 'Add Contribution'),
                                    style: TextButton.styleFrom(foregroundColor: tokens.primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Travel Wishlist Tab
                    ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _travelPlaces.length,
                      itemBuilder: (context, index) {
                        final place = _travelPlaces[index];
                        return TiltCard3D(
                          child: GlassCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Text('✈️', style: TextStyle(fontSize: 28)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        place.destination,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                                      ),
                                      Text(
                                        '${place.country ?? ""} • ${place.targetSeason ?? ""}',
                                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                if (place.isVisited)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                    child: const Text('Visited ✅', style: TextStyle(fontSize: 11, color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Bottom Banner Ad
              const AdaptiveAdBannerWidget(screenName: 'goals_habits'),
            ],
          ),
        ),
      ),
    );
  }
}
