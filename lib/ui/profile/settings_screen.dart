import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/app_repository.dart';
import '../../services/push_notification_service.dart';

class SettingsScreen extends StatefulWidget {
  final AppRepository appRepo;

  const SettingsScreen({super.key, required this.appRepo});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _quietHoursEnabled = true;
  bool _nudgesEnabled = true;
  bool _reduceMotion = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _quietHoursEnabled = prefs.getBool('nudge_quiet_hours_toggle') ?? true;
      _nudgesEnabled = prefs.getBool('nudge_enabled_toggle') ?? true;
      _reduceMotion = prefs.getBool('reduce_motion_toggle') ?? false;
    });
  }

  Future<void> _toggleQuietHours(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('nudge_quiet_hours_toggle', val);
    setState(() => _quietHoursEnabled = val);
    await PushNotificationService.instance.updateQuietHours(enabled: val);
  }

  Future<void> _toggleNudges(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('nudge_enabled_toggle', val);
    setState(() => _nudgesEnabled = val);
  }

  Future<void> _toggleReduceMotion(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reduce_motion_toggle', val);
    setState(() => _reduceMotion = val);
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C0924),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account Permanently?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: const Text(
          'This action is irreversible. It will immediately delete your profile, sever all active connections, erase all 30-day streaks and daily thoughts, and purge all your data.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              setState(() => _isDeleting = true);
              HapticFeedback.heavyImpact();
              await widget.appRepo.deleteAccount();
              if (mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Confirm Deletion', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      backgroundColor: const Color(0xFF140816),
      appBar: AppBar(
        title: const Text('Settings & Privacy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Smart Nudges & Notifications Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notifications & Smart Nudges',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: tokens.primary,
                    title: const Text('Smart Inactivity Nudges', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Alert only if inactive for 2 days or task is pending today.', style: TextStyle(color: Colors.white60, fontSize: 12)),
                    value: _nudgesEnabled,
                    onChanged: _toggleNudges,
                  ),
                  const Divider(color: Colors.white12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: tokens.primary,
                    title: const Text('Quiet Hours (10 PM - 8 AM)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Suppresses all nudges during bedtime.', style: TextStyle(color: Colors.white60, fontSize: 12)),
                    value: _quietHoursEnabled,
                    onChanged: _toggleQuietHours,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Accessibility / Performance Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Performance & Motion',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: tokens.primary,
                    title: const Text('Reduce Motion', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Disables floating particles and 3D tilts for battery saving or accessibility.', style: TextStyle(color: Colors.white60, fontSize: 12)),
                    value: _reduceMotion,
                    onChanged: _toggleReduceMotion,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Danger Zone Card
            GlassCard(
              backgroundColor: Colors.red.withOpacity(0.08),
              borderColor: Colors.redAccent.withOpacity(0.3),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Danger Zone',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.redAccent),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Permanently delete your profile, connections, and all data from our servers.',
                    style: TextStyle(fontSize: 13, color: Colors.white60),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isDeleting ? null : _confirmDeleteAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isDeleting
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white))
                        : const Text('Delete My Account & Data', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
