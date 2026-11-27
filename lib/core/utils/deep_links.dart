class DeepLinkHandler {
  /// Extracts the target handle from an invite link like https://love.app/u/starry_bloom42
  static String? parseHandleFromUrl(String url) {
    if (url.contains('/u/')) {
      final parts = url.split('/u/');
      if (parts.length > 1) {
        final handle = parts[1].split('?').first.split('#').first.trim();
        return handle.startsWith('@') ? handle : '@$handle';
      }
    }
    if (url.startsWith('@')) {
      return url.trim();
    }
    return null;
  }

  /// Builds the Google Play Store fallback URL for sharing
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=com.twogether.love';
}
