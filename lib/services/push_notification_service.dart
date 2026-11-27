import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

class PushNotificationService {
  static final PushNotificationService instance = PushNotificationService._internal();
  PushNotificationService._internal();

  bool _isInitialized = false;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  /// Requests notification permission with graceful fallback
  Future<bool> requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      final granted = status.isGranted;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_granted', granted);

      if (granted) {
        await _registerDeviceToken();
      }
      return granted;
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      return false;
    }
  }

  /// Registers the device FCM token into Supabase device_tokens
  Future<void> _registerDeviceToken() async {
    try {
      // In production with Firebase configured, fetch from FirebaseMessaging.instance.getToken()
      _fcmToken ??= 'fcm_token_dev_${DateTime.now().millisecondsSinceEpoch}';

      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.from('device_tokens').upsert({
          'user_id': user.id,
          'fcm_token': _fcmToken,
          'platform': 'android',
          'notifications_enabled': true,
          'quiet_hours_enabled': true,
          'quiet_hours_start': 22,
          'quiet_hours_end': 8,
          'updated_at': DateTime.now().toIso8601String(),
        });
        debugPrint('FCM Token registered successfully: $_fcmToken');
      }
    } catch (e) {
      debugPrint('Error registering device token in Supabase: $e');
    }
  }

  /// Updates quiet hours preferences in device_tokens
  Future<void> updateQuietHours({
    required bool enabled,
    int startHour = 22,
    int endHour = 8,
  }) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null && _fcmToken != null) {
        await Supabase.instance.client
            .from('device_tokens')
            .update({
              'quiet_hours_enabled': enabled,
              'quiet_hours_start': startHour,
              'quiet_hours_end': endHour,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', user.id)
            .eq('fcm_token', _fcmToken!);
      }
    } catch (e) {
      debugPrint('Error updating quiet hours: $e');
    }
  }
}
