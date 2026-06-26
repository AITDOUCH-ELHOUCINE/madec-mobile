import 'package:app_badge_plus/app_badge_plus.dart';

/// Updates the launcher icon badge (iOS + supported Android launchers).
class AppBadgeService {
  Future<void> setCount(int count) async {
    try {
      final supported = await AppBadgePlus.isSupported();
      if (!supported) return;
      if (count <= 0) {
        await AppBadgePlus.updateBadge(0);
      } else {
        await AppBadgePlus.updateBadge(count);
      }
    } catch (_) {
      // Badge is best-effort on some devices.
    }
  }

  Future<void> clear() => setCount(0);
}
