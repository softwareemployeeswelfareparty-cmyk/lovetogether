import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/config/theme_tokens.dart';
import 'package:love_app/core/utils/deep_links.dart';
import 'package:love_app/core/utils/id_generator.dart';

void main() {
  group('Connection Privacy & Identity Tests', () {
    test('IdGenerator creates Instagram-style handles starting with @', () {
      final handle1 = IdGenerator.generateHandle();
      expect(handle1.startsWith('@'), isTrue);
      expect(handle1.length, greaterThan(4));

      final handleCustom = IdGenerator.generateHandle('Alex Rivera');
      expect(handleCustom.startsWith('@alex_river'), isTrue);
    });

    test('Deep link parser accurately extracts handle from URLs', () {
      const url = 'https://love.app/u/starry_bloom42';
      final parsed = DeepLinkHandler.parseHandleFromUrl(url);
      expect(parsed, '@starry_bloom42');

      const urlWithQuery = 'https://love.app/u/alex_9824?ref=share';
      final parsedQuery = DeepLinkHandler.parseHandleFromUrl(urlWithQuery);
      expect(parsedQuery, '@alex_9824');

      final direct = DeepLinkHandler.parseHandleFromUrl('@direct_handle');
      expect(direct, '@direct_handle');
    });

    test('Theme tokens are distinct across Love, Friend and Crush spaces', () {
      final loveTokens = AppThemeTokens.of(PairType.love);
      final friendTokens = AppThemeTokens.of(PairType.friend);
      final crushTokens = AppThemeTokens.of(PairType.crush);

      expect(loveTokens.primary, isNot(equals(friendTokens.primary)));
      expect(loveTokens.primary, isNot(equals(crushTokens.primary)));
      expect(friendTokens.primary, isNot(equals(crushTokens.primary)));

      expect(loveTokens.pairType, PairType.love);
      expect(friendTokens.pairType, PairType.friend);
      expect(crushTokens.pairType, PairType.crush);

      expect(loveTokens.themeLabel, contains('Love'));
      expect(friendTokens.themeLabel, contains('Friend'));
      expect(crushTokens.themeLabel, contains('Crush'));
    });

    test('Strict Privacy: Handle format and non-discoverability validation', () {
      expect(IdGenerator.isValidHandle('@priya_123'), isTrue);
      expect(IdGenerator.isValidHandle('@alex_mylove'), isTrue);
      expect(IdGenerator.isValidHandle('invalid_handle_without_at'), isFalse);
      expect(IdGenerator.isValidHandle('@ab'), isFalse); // Too short
    });
  });
}
