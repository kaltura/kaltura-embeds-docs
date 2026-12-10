import 'package:shared_preferences/shared_preferences.dart';

// The conversation thread ID, saved on the device so the next session resumes the conversation.
abstract final class ThreadStorage {
  static const _key = 'threadId';

  static late final SharedPreferencesWithCache _preferences;

  // Call once before runApp: reads are synchronous after this.
  static Future<void> init() async {
    _preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_key}),
    );
  }

  static String? read() => _preferences.getString(_key);

  static Future<void> save(String threadId) =>
      _preferences.setString(_key, threadId);

  static Future<void> clear() => _preferences.remove(_key);
}
