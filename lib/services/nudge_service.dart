import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NudgeService {
  static const String keyLastActive = 'nudge_last_active_epoch';
  static const String keyNudgesEnabled = 'nudge_enabled_toggle';
  static const String keyQuietHoursEnabled = 'nudge_quiet_hours_toggle';

  /// Records user activity timestamp
  static Future<void> recordUserActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyLastActive, DateTime.now().millisecondsSinceEpoch);
  }

  /// Determines if an inactivity nudge should be sent
  /// Push ONLY if user was inactive for 2 days or hasn't completed today's task.
  /// No nudge if already active or within quiet hours.
  static Future<bool> shouldSendInactivityNudge({
    required bool hasCompletedTodayTask,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(keyNudgesEnabled) ?? true;
    if (!enabled) return false;

    // Check quiet hours (e.g. 10 PM to 8 AM)
    final quietHours = prefs.getBool(keyQuietHoursEnabled) ?? true;
    if (quietHours) {
      final hour = DateTime.now().hour;
      if (hour >= 22 || hour < 8) {
        debugPrint('Nudge suppressed: currently in quiet hours ($hour:00).');
        return false;
      }
    }

    // Check inactivity
    final lastActiveEpoch = prefs.getInt(keyLastActive) ?? DateTime.now().millisecondsSinceEpoch;
    final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveEpoch);
    final daysInactive = DateTime.now().difference(lastActive).inDays;

    if (daysInactive >= 2 || !hasCompletedTodayTask) {
      return true;
    }

    return false;
  }
}
