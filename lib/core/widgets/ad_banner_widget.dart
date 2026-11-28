import 'package:flutter/material.dart';
import '../../services/ad_service.dart';

class AdaptiveAdBannerWidget extends StatelessWidget {
  final String screenName;

  const AdaptiveAdBannerWidget({
    super.key,
    required this.screenName,
  });

  @override
  Widget build(BuildContext context) {
    final adService = AdService();
    if (!adService.isAdPermitted(AdType.banner, screenName: screenName)) {
      return const SizedBox.shrink();
    }

    // Adaptive banner container (Safe fallback rendering Google Test ad placeholder)
    return Container(
      width: double.infinity,
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.amber.withOpacity(0.5)),
            ),
            child: const Text(
              'Ad',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Google AdMob Banner (Test ID)',
            style: TextStyle(fontSize: 11, color: Colors.white38),
          ),
        ],
      ),
    );
  }
}
