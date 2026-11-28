import 'dart:math';
import '../../config/env.dart';

class IdGenerator {
  static const _adjectives = [
    'starry', 'cosmic', 'sweet', 'golden', 'gentle', 'velvet', 'dreamy',
    'sunny', 'lunar', 'radiant', 'honey', 'sparkling', 'warm', 'blushing',
  ];

  static const _nouns = [
    'spark', 'heart', 'bloom', 'comet', 'melody', 'clover', 'haven',
    'breeze', 'ember', 'petal', 'horizon', 'starlight', 'serenade', 'orbit',
  ];

  /// Generates an Instagram-style handle like @starry_bloom42
  static String generateHandle([String? baseName]) {
    final rand = Random();
    final num = rand.nextInt(900) + 100; // 100-999

    if (baseName != null && baseName.trim().isNotEmpty) {
      final sanitized = baseName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
      final prefix = sanitized.length > 10 ? sanitized.substring(0, 10) : sanitized;
      return '@${prefix}_$num';
    }

    final adj = _adjectives[rand.nextInt(_adjectives.length)];
    final noun = _nouns[rand.nextInt(_nouns.length)];
    return '@${adj}_${noun}$num';
  }

  /// Validates a handle format (@username_123)
  static bool isValidHandle(String handle) {
    return RegExp(r'^@[a-z0-9_]{3,30}$').hasMatch(handle.toLowerCase());
  }

  /// Extracts handle from an invite link (app.link/u/<handle>)
  static String? extractHandleFromLink(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final segments = uri.pathSegments;
    if (segments.length >= 2 && segments[0] == 'u') {
      return '@${segments[1]}';
    }
    return null;
  }

  /// Builds a shareable invite link for a unique user handle
  static String buildInviteLink(String handle) {
    final clean = handle.startsWith('@') ? handle.substring(1) : handle;
    return '${Env.appLinkPrefix}$clean';
  }
}
