class AdConfig {
  // Google Official Test Ad Unit IDs (Android)
  static const String testAppOpenId = 'ca-app-pub-3940256099942544/9257395921';
  static const String testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String testNativeId = 'ca-app-pub-3940256099942544/2247696110';

  // Configurable production ad unit IDs (Swap here for release)
  static String appOpenAdUnitId = testAppOpenId;
  static String bannerAdUnitId = testBannerId;
  static String interstitialAdUnitId = testInterstitialId;
  static String rewardedAdUnitId = testRewardedId;
  static String nativeAdUnitId = testNativeId;

  // Global Frequency Caps & Interval Constraints
  static const int interstitialIntervalMinutes = 30;
  static const int maxInterstitialsPerDay = 4;
  static const int minDaysAfterSignupForInterstitial = 3;
  static const int appOpenIntervalHours = 4;
  static const int maxRewardedPerDay = 6;

  // Sensitive Screens where ads are strictly forbidden
  static const List<String> forbiddenScreens = [
    'onboarding',
    'otp_login',
    'permissions',
    'crush_diary',
    'personal_journal',
    'safe_status',
    'together_room_playing',
    'push_flow',
    'account_deletion',
    'privacy_settings',
  ];

  static bool isScreenForbidden(String screenName) {
    return forbiddenScreens.contains(screenName.toLowerCase());
  }
}
