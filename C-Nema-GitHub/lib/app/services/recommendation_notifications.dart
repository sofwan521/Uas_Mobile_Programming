import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecommendationNotifications {
  RecommendationNotifications._();

  static const _channel = MethodChannel('cnema/recommendations');

  static String _enabledKey(String owner) =>
      'cnema.notification.enabled.$owner';
  static String _lastDateKey(String owner) => 'cnema.notification.last.$owner';

  static Future<bool> isEnabled(String owner) async =>
      (await SharedPreferences.getInstance()).getBool(_enabledKey(owner)) ??
      false;

  static Future<bool> requestAndEnable(String owner) async {
    final allowed =
        await _channel.invokeMethod<bool>('requestPermission') ?? false;
    if (allowed) {
      await (await SharedPreferences.getInstance()).setBool(
        _enabledKey(owner),
        true,
      );
    }
    return allowed;
  }

  static Future<void> maybeShowOncePerDay({
    required String owner,
    required String genre,
    required String movieTitle,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    if (!(preferences.getBool(_enabledKey(owner)) ?? false)) return;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (preferences.getString(_lastDateKey(owner)) == today) return;
    final shown = await _channel.invokeMethod<bool>('show', {
      'title': 'Movie picks for $genre',
      'body': 'A highly rated $genre movie is ready: $movieTitle',
    });
    if (shown == true) await preferences.setString(_lastDateKey(owner), today);
  }
}
