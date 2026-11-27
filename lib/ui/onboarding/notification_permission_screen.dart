import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../services/push_notification_service.dart';
import 'connect_step_screen.dart';

class NotificationPermissionScreen extends StatefulWidget {
  final String userName;
  final String userHandle;
  final String avatarEmoji;
  final PairType initialType;
  final VoidCallback onComplete;

  const NotificationPermissionScreen({
    super.key,
    required this.userName,
    required this.userHandle,
    required this.avatarEmoji,
    required this.initialType,
    required this.onComplete,
  });

  @override
  State<NotificationPermissionScreen> createState() => _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState extends State<NotificationPermissionScreen> {
  bool _isRequesting = false;

  Future<void> _requestPermission() async {
    setState(() => _isRequesting = true);
    HapticFeedback.lightImpact();

    // Requests real Android notification permission & registers FCM token
    final granted = await PushNotificationService.instance.requestNotificationPermission();
    setState(() => _isRequesting = false);

    _proceed();
  }

  void _proceed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConnectStepScreen(
          userName: widget.userName,
          userHandle: widget.userHandle,
          avatarEmoji: widget.avatarEmoji,
          initialType: widget.initialType,
          onComplete: widget.onComplete,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.initialType);

    return Scaffold(
      body: AnimatedMeshGradientBackground(
        pairType: widget.initialType,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),

                // Animated Bell / Heart Orb
                Center(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: tokens.accentGradient,
                      boxShadow: [
                        BoxShadow(
                          color: tokens.primary.withOpacity(0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 54,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                const Text(
                  'Never Miss a Special Moment',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                // Subtitle
                Text(
                  'Notifications keep your streak alive and let you feel silent pings the instant your partner is thinking of you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: tokens.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Benefits Glass List
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildBenefitRow(
                        Icons.local_fire_department_rounded,
                        'Streak At Risk Alerts',
                        'Gentle alert before midnight if today\'s task is incomplete.',
                        tokens,
                      ),
                      const Divider(color: Colors.white12, height: 24),
                      _buildBenefitRow(
                        Icons.favorite_rounded,
                        'Silent Pings ("Thinking of You")',
                        'One-tap vibration without needing to text.',
                        tokens,
                      ),
                      const Divider(color: Colors.white12, height: 24),
                      _buildBenefitRow(
                        Icons.bedtime_rounded,
                        'Respects Quiet Hours',
                        'Zero disturbance between 10:00 PM and 8:00 AM.',
                        tokens,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Action Buttons
                ElevatedButton(
                  onPressed: _isRequesting ? null : _requestPermission,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: _isRequesting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Enable Notifications',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
                const SizedBox(height: 12),

                TextButton(
                  onPressed: _proceed,
                  child: Text(
                    'Maybe Later',
                    style: TextStyle(
                      color: tokens.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String title, String subtitle, AppThemeTokens tokens) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tokens.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: tokens.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: tokens.textSecondary, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
