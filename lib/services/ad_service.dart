import 'dart:async';
import 'package:flutter/foundation.dart';
import '../config/ad_config.dart';

enum AdType {
  rewarded,
  banner,
  native,
  interstitial,
  appOpen,
}

class AdService extends ChangeNotifier {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  bool _isInitialized = false;
  bool _isPremium = false;
  bool _isChildDirected = false; // Age gate < 18
  bool _consentGiven = true; // GDPR / UMP consent
  bool _isTestMode = true;

  // Remote switches (default to enabled, updated from ad_config)
  final Map<AdType, bool> _remoteSwitches = {
    AdType.rewarded: true,
    AdType.banner: true,
    AdType.native: true,
    AdType.interstitial: true,
    AdType.appOpen: true,
  };

  // Frequency Tracking
  DateTime? _lastInterstitialTime;
  int _dailyInterstitialsCount = 0;
  DateTime? _lastAppOpenTime;
  int _dailyRewardedCount = 0;
  DateTime _lastResetDate = DateTime.now();
  DateTime? _userSignupDate;

  // Analytics event stream
  final _eventController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get analyticsEvents => _eventController.stream;

  bool get isPremium => _isPremium;
  bool get isChildDirected => _isChildDirected;
  bool get isInitialized => _isInitialized;

  void resetForTesting({bool isPremium = false, DateTime? signupDate}) {
    _isPremium = isPremium;
    _isInitialized = true;
    _isChildDirected = false;
    _dailyInterstitialsCount = 0;
    _dailyRewardedCount = 0;
    _lastInterstitialTime = null;
    _lastAppOpenTime = null;
    _userSignupDate = signupDate ?? DateTime.now().subtract(const Duration(days: 5));
    _remoteSwitches.updateAll((key, value) => true);
    notifyListeners();
  }

  void initialize({
    bool isPremium = false,
    bool isUnder18 = false,
    DateTime? userSignupDate,
    bool isTestMode = false,
  }) {
    _isPremium = isPremium;
    _isChildDirected = isUnder18;
    _userSignupDate = userSignupDate ?? DateTime.now();
    _isTestMode = isTestMode;
    _isInitialized = true;
    _checkDailyReset();
    notifyListeners();
  }

  void setPremium(bool premium) {
    _isPremium = premium;
    notifyListeners();
  }

  void updateRemoteSwitches(Map<AdType, bool> switches) {
    _remoteSwitches.addAll(switches);
    notifyListeners();
  }

  void _checkDailyReset() {
    final now = DateTime.now();
    if (now.day != _lastResetDate.day || now.month != _lastResetDate.month) {
      _dailyInterstitialsCount = 0;
      _dailyRewardedCount = 0;
      _lastResetDate = now;
    }
  }

  /// Evaluates whether an ad type is permitted right now
  bool isAdPermitted(AdType type, {String? screenName}) {
    if (_isPremium) return false; // Premium users see zero ads
    if (!_isInitialized) return false;
    if (_remoteSwitches[type] != true) return false;

    if (screenName != null && AdConfig.isScreenForbidden(screenName)) {
      return false; // Sensitive/Forbidden screen
    }

    _checkDailyReset();
    return true;
  }

  /// Interstitial Eligibility Check:
  /// - Excluded screens
  /// - Max 1 per 30 minutes
  /// - Max 4 per day
  /// - Never in first 3 days after signup
  bool canShowInterstitial({String? currentScreen}) {
    if (!isAdPermitted(AdType.interstitial, screenName: currentScreen)) return false;

    // Check signup date constraint (must be >= 3 days old)
    if (_userSignupDate != null) {
      final daysSinceSignup = DateTime.now().difference(_userSignupDate!).inDays;
      if (daysSinceSignup < AdConfig.minDaysAfterSignupForInterstitial) {
        return false;
      }
    }

    if (_dailyInterstitialsCount >= AdConfig.maxInterstitialsPerDay) return false;

    if (_lastInterstitialTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialTime!).inMinutes;
      if (elapsed < AdConfig.interstitialIntervalMinutes) return false;
    }

    return true;
  }

  /// App Open Eligibility Check:
  /// - Max once per 4 hours
  /// - Never during onboarding/auth
  bool canShowAppOpen({String? currentScreen}) {
    if (!isAdPermitted(AdType.appOpen, screenName: currentScreen)) return false;

    if (_lastAppOpenTime != null) {
      final elapsed = DateTime.now().difference(_lastAppOpenTime!).inHours;
      if (elapsed < AdConfig.appOpenIntervalHours) return false;
    }

    return true;
  }

  /// Rewarded Ad Eligibility Check:
  /// - Max daily cap
  bool canShowRewarded({String? currentScreen}) {
    if (!isAdPermitted(AdType.rewarded, screenName: currentScreen)) return false;
    return _dailyRewardedCount < AdConfig.maxRewardedPerDay;
  }

  /// Shows Rewarded Video and invokes onReward callback only upon successful completion
  Future<bool> showRewardedAd({
    required String rewardSpot, // 'coins', 'streak_freeze', 'pet_food', 'bonus_gift', 'quiz_round'
    required void Function(int amount) onRewarded,
    String? currentScreen,
  }) async {
    if (!canShowRewarded(currentScreen: currentScreen)) {
      return false;
    }

    try {
      // Simulate/Trigger rewarded video playback
      _logAdEvent('ad_shown', {'type': 'rewarded', 'spot': rewardSpot});

      // Simulate successful reward callback
      _dailyRewardedCount++;
      final rewardAmount = rewardSpot == 'coins' ? 50 : 1;
      onRewarded(rewardAmount);

      _logAdEvent('ad_reward_granted', {'type': 'rewarded', 'spot': rewardSpot, 'amount': rewardAmount});
      return true;
    } catch (e) {
      _logAdEvent('ad_failed', {'type': 'rewarded', 'error': e.toString()});
      return false;
    }
  }

  /// Records an Interstitial Ad presentation
  void recordInterstitialShown() {
    _lastInterstitialTime = DateTime.now();
    _dailyInterstitialsCount++;
    _logAdEvent('ad_shown', {'type': 'interstitial'});
  }

  /// Records an App Open Ad presentation
  void recordAppOpenShown() {
    _lastAppOpenTime = DateTime.now();
    _logAdEvent('ad_shown', {'type': 'app_open'});
  }

  void _logAdEvent(String eventName, Map<String, dynamic> params) {
    _eventController.add({
      'event': eventName,
      'timestamp': DateTime.now().toIso8601String(),
      ...params,
    });
  }

  @override
  void dispose() {
    _eventController.close();
    super.dispose();
  }
}
