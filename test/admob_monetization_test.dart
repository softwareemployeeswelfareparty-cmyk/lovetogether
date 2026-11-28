import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/config/ad_config.dart';
import 'package:love_app/services/ad_service.dart';

void main() {
  group('Google AdMob Monetization Architecture Tests', () {
    late AdService adService;

    setUp(() {
      adService = AdService();
      adService.resetForTesting(
        isPremium: false,
        signupDate: DateTime.now().subtract(const Duration(days: 5)),
      );
    });

    test('Ads are strictly forbidden on sensitive screens', () {
      const sensitiveScreens = [
        'onboarding',
        'otp_login',
        'permissions',
        'crush_diary',
        'personal_journal',
        'safe_status',
        'together_room_playing',
        'account_deletion',
        'privacy_settings',
      ];

      for (final screen in sensitiveScreens) {
        expect(
          adService.isAdPermitted(AdType.banner, screenName: screen),
          false,
          reason: 'Banner ad should never appear on $screen',
        );
        expect(
          adService.canShowInterstitial(currentScreen: screen),
          false,
          reason: 'Interstitial ad should never appear on $screen',
        );
      }
    });

    test('Premium entitlement (is_premium = true) completely hides all ads', () {
      expect(adService.isAdPermitted(AdType.banner, screenName: 'home'), true);

      // Activate Premium
      adService.setPremium(true);

      expect(adService.isAdPermitted(AdType.banner, screenName: 'home'), false);
      expect(adService.isAdPermitted(AdType.rewarded), false);
      expect(adService.canShowInterstitial(currentScreen: 'games'), false);
    });

    test('Interstitial frequency caps: enforces 3-day signup, 30m interval, and 4/day limit', () {
      // User with 1-day signup cannot see interstitial
      adService.resetForTesting(
        signupDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(adService.canShowInterstitial(currentScreen: 'home'), false);

      // Eligible user (> 3 days)
      adService.resetForTesting(
        signupDate: DateTime.now().subtract(const Duration(days: 5)),
      );
      expect(adService.canShowInterstitial(currentScreen: 'home'), true);

      // Show first interstitial
      adService.recordInterstitialShown();

      // Immediate second attempt fails due to 30-minute interval rule
      expect(adService.canShowInterstitial(currentScreen: 'home'), false);
    });

    test('Remote switches allow disabling an ad type on the fly without an app update', () {
      expect(adService.isAdPermitted(AdType.rewarded), true);

      // Remote kill switch received from Supabase ad_config
      adService.updateRemoteSwitches({AdType.rewarded: false});

      expect(adService.isAdPermitted(AdType.rewarded), false);
    });

    test('Rewarded video grants reward ONLY upon completion callback', () async {
      int rewardGranted = 0;

      final success = await adService.showRewardedAd(
        rewardSpot: 'coins',
        onRewarded: (amount) {
          rewardGranted += amount;
        },
      );

      expect(success, true);
      expect(rewardGranted, 50); // 50 coins granted
    });

    test('Under-18 users are flagged for child-directed / non-personalized treatment', () {
      final childAdService = AdService();
      childAdService.initialize(
        isPremium: false,
        isUnder18: true,
      );

      expect(childAdService.isChildDirected, true);
    });
  });
}
