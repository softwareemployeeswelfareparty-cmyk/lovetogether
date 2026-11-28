import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/shared_plan_model.dart';
import '../../data/repositories/app_repository.dart';

class SharedPlansScreen extends StatefulWidget {
  final AppRepository appRepo;

  const SharedPlansScreen({super.key, required this.appRepo});

  @override
  State<SharedPlansScreen> createState() => _SharedPlansScreenState();
}

class _SharedPlansScreenState extends State<SharedPlansScreen> {
  final List<SharedPlanModel> _plans = [
    SharedPlanModel(
      id: 'plan_1',
      pairId: 'pair_1',
      createdBy: 'partner_1',
      title: 'Stargazing & Picnic at Sunset Point',
      planDate: DateTime.now().add(const Duration(days: 2)),
      planTime: '17:30',
      placeNote: 'East Cliff Park (bring cozy blanket)',
      leaveByTime: '16:45',
      status: PlanStatus.accepted,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    SharedPlanModel(
      id: 'plan_2',
      pairId: 'pair_1',
      createdBy: 'partner_1',
      title: 'Acoustic Coffee Live Session',
      planDate: DateTime.now().add(const Duration(days: 5)),
      planTime: '19:00',
      placeNote: 'Old Town Cafe',
      leaveByTime: '18:15',
      status: PlanStatus.proposed,
      createdAt: DateTime.now(),
    ),
  ];

  final _titleController = TextEditingController();
  final _timeController = TextEditingController();
  final _placeController = TextEditingController();
  final _leaveByController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    _placeController.dispose();
    _leaveByController.dispose();
    super.dispose();
  }

  void _showAddPlanModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B0B1D),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Propose a New Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Plan Title', filled: true),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _timeController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Time (e.g. 18:30)', filled: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _leaveByController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Leave-by Time', filled: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _placeController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Place / Meeting Note', filled: true),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                HapticFeedback.lightImpact();
                setState(() {
                  _plans.insert(
                    0,
                    SharedPlanModel(
                      id: 'plan_${DateTime.now().millisecondsSinceEpoch}',
                      pairId: widget.appRepo.activePairId ?? 'default',
                      createdBy: widget.appRepo.currentUserProfile?.id ?? 'me',
                      title: title,
                      planDate: DateTime.now().add(const Duration(days: 3)),
                      planTime: _timeController.text.trim().isEmpty ? '18:00' : _timeController.text.trim(),
                      placeNote: _placeController.text.trim(),
                      leaveByTime: _leaveByController.text.trim(),
                      status: PlanStatus.proposed,
                      createdAt: DateTime.now(),
                    ),
                  );
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Plan proposed to your partner! 📅')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
              ),
              child: const Text('Send Proposal to Partner'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Plans Calendar'),
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPlanModal,
        backgroundColor: tokens.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _plans.length,
            itemBuilder: (ctx, i) {
              final plan = _plans[i];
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: plan.status == PlanStatus.accepted
                                  ? Colors.green.withOpacity(0.3)
                                  : tokens.primary.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              plan.status.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: plan.status == PlanStatus.accepted ? Colors.greenAccent : Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '${plan.planDate.day}/${plan.planDate.month} @ ${plan.planTime}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        plan.title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      if (plan.placeNote != null && plan.placeNote!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: Colors.white60, size: 16),
                            const SizedBox(width: 4),
                            Text(plan.placeNote!, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                          ],
                        ),
                      ],
                      if (plan.leaveByTime != null && plan.leaveByTime!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.directions_walk_rounded, color: tokens.accent, size: 16),
                            const SizedBox(width: 4),
                            Text('Leave by: ${plan.leaveByTime}', style: TextStyle(fontSize: 12, color: tokens.accent)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
