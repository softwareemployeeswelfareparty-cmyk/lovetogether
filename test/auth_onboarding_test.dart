import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:love_app/data/repositories/auth_repository.dart';
import 'package:love_app/config/theme_tokens.dart';
import 'package:love_app/core/utils/id_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 1 - Step 1: Auth & OTP Validation Tests', () {
    test('OTP validation enforces 6 to 8 digits code format', () async {
      final authRepo = AuthRepository(client: null);
      await authRepo.init();

      // Send OTP to set pending email
      await authRepo.sendEmailOtp('test@love.app', isSignUp: true);
      expect(authRepo.pendingEmail, 'test@love.app');

      // Less than 6 digits must be rejected
      final shortRes = await authRepo.verifyOtp('12345');
      expect(shortRes, isFalse);
      expect(authRepo.errorMessage, contains('6-8'));

      // More than 8 digits must be rejected
      final longRes = await authRepo.verifyOtp('123456789');
      expect(longRes, isFalse);
      expect(authRepo.errorMessage, contains('6-8'));

      // 6 digits format is accepted
      final valid6Res = await authRepo.verifyOtp('123456');
      expect(valid6Res, isTrue);
      expect(authRepo.isAuthenticated, isTrue);
    });

    test('8-digit OTP format is accepted and authenticated', () async {
      final authRepo = AuthRepository(client: null);
      await authRepo.init();

      await authRepo.sendEmailOtp('couple@love.app', isSignUp: true);
      expect(authRepo.pendingEmail, 'couple@love.app');

      // 8 digits code (matching Supabase 8-digit OTP)
      final valid8Res = await authRepo.verifyOtp('35657733');
      expect(valid8Res, isTrue);
      expect(authRepo.isAuthenticated, isTrue);
    });

    test('Bilingual language toggle persists English and Tamil correctly', () async {
      final authRepo = AuthRepository(client: null);
      await authRepo.init();

      expect(authRepo.language, 'en');
      expect(authRepo.isTamil, isFalse);

      authRepo.setLanguage('ta');
      expect(authRepo.language, 'ta');
      expect(authRepo.isTamil, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), 'ta');
    });
  });

  group('Phase 1 - Step 3: Onboarding & Mode Selection Tests', () {
    test('Three connection modes supported: Love, Friend, and Crush', () {
      expect(PairType.values, contains(PairType.love));
      expect(PairType.values, contains(PairType.friend));
      expect(PairType.values, contains(PairType.crush));

      final loveTokens = AppThemeTokens.of(PairType.love);
      expect(loveTokens.themeLabel, 'Love Space');

      final friendTokens = AppThemeTokens.of(PairType.friend);
      expect(friendTokens.themeLabel, 'Friend Space');

      final crushTokens = AppThemeTokens.of(PairType.crush);
      expect(crushTokens.themeLabel, 'Crush Space');
      expect(crushTokens.primary, isNotNull);
    });

    test('Unique Handle & Shareable Invite Link generation', () {
      final handle = IdGenerator.generateHandle('Priya');
      expect(handle, startsWith('@priya_'));
      expect(IdGenerator.isValidHandle(handle), isTrue);

      final link = IdGenerator.buildInviteLink(handle);
      expect(link, startsWith('https://love.app/u/priya_'));

      final extracted = IdGenerator.extractHandleFromLink(link);
      expect(extracted, handle);
    });
  });
}
