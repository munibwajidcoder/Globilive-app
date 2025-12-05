import 'package:shared_preferences/shared_preferences.dart';

class SharePreferenceHelper {
  static const String firstTimeKey = "is_first_time";
  static const String signedInKey = "is_signed_in";
  static const String personalCompleteKey = "personal_complete";
  static const String userIdKey = "user_id";
  static const String rememberMeKey = "remember_me";
  static const String savedEmailKey = "saved_email";
  static const String savedPasswordKey = "saved_password";
  static const String loggedOutKey = "is_logged_out";
  static const String isNotificationsEnabledKey = "is_notifications_enabled";

  static Future<void> setLoggedOut(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedOutKey, value);
  }

  static Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isNotificationsEnabledKey, value);
  }

  static Future<bool> isNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(isNotificationsEnabledKey) ?? true;
  }

  static Future<bool> getLoggedOut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(loggedOutKey) ?? false;
  }

  // ✅ Save Remember Me state
  static Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(rememberMeKey, value);
  }

  // ✅ Get Remember Me state
  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(rememberMeKey) ?? false;
  }

  // ✅ Save credentials (only email if you prefer)
  static Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(savedEmailKey, email);
    await prefs.setString(savedPasswordKey, password);
  }

  // ✅ Retrieve saved credentials
  static Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "email": prefs.getString(savedEmailKey),
      "password": prefs.getString(savedPasswordKey),
    };
  }

  // ✅ Clear credentials when unchecked
  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(savedEmailKey);
    await prefs.remove(savedPasswordKey);
  }

  /// Check if first time
  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(firstTimeKey) ?? true; // default true if not set
  }

  /// Set not first time
  static Future<void> setNotFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(firstTimeKey, false);
  }

  /// Mark user as signed in and optionally store uid
  static Future<void> setSignedIn({required bool value, String? uid}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(signedInKey, value);
    if (uid != null) await prefs.setString(userIdKey, uid);
  }

  static Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(signedInKey) ?? false;
  }

  static Future<void> setPersonalDetailsComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(personalCompleteKey, value);
  }

  static Future<bool> isPersonalDetailsComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(personalCompleteKey) ?? false;
  }

  static Future<void> setUserId(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userIdKey, uid);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userIdKey);
  }
}
