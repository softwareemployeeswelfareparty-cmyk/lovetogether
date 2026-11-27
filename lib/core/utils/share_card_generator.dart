import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import 'deep_links.dart';

class ShareCardGenerator {
  /// Captures a RepaintBoundary key and shares to Instagram Stories / WhatsApp / System sheet
  static Future<void> captureAndShare({
    required GlobalKey boundaryKey,
    required String taskTitle,
    required int dayNumber,
    required int streakCount,
    required String handle,
    required PairType pairType,
  }) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/streak_day_${dayNumber}_share.png');
      await file.writeAsBytes(pngBytes);

      final shareText = 'Day $dayNumber completed on Love! 🔥 Current streak: $streakCount days.\n'
          'Connect with me: https://love.app/u/${handle.replaceAll('@', '')}\n'
          'Get the app: ${DeepLinkHandler.playStoreUrl}';

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: shareText,
        subject: 'Day $dayNumber Streak on Love App',
      );
    } catch (e) {
      debugPrint('Error generating share card: $e');
    }
  }

  /// Builds the 9:16 Story Card Widget
  static Widget buildStoryCard({
    required String taskTitle,
    required int dayNumber,
    required int streakCount,
    required String userHandle,
    required PairType pairType,
  }) {
    final tokens = AppThemeTokens.of(pairType);
    final isLove = pairType == PairType.love;

    return Container(
      width: 360,
      height: 640, // 9:16 aspect ratio preview
      decoration: BoxDecoration(
        gradient: tokens.backgroundGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          // Background ambient circles
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.primary.withOpacity(0.25),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.secondary.withOpacity(0.2),
              ),
            ),
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // App Brand
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: tokens.accentGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isLove ? Icons.favorite_rounded : Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'LOVE & BESTIES',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 2),

                // Streak Flame Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    color: tokens.primary.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: tokens.primary.withOpacity(0.5), width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: tokens.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$streakCount DAY STREAK',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Day Challenge Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.18)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: tokens.secondary.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'DAY $dayNumber COMPLETED',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: tokens.secondary,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        taskTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                // Footer with Handle and Invite CTA
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.link_rounded, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Connect on Love: $userHandle',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Daily Streaks • Private Space • Synced Music',
                  style: TextStyle(
                    fontSize: 11,
                    color: tokens.textSecondary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
