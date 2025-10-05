import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyBloodType = 'blood_type';
  static const String keyIsLoggedIn = 'is_logged_in';

  static Future<void> saveSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyUserId, user['id']);
    await prefs.setString(keyUserName, user['name']);
    await prefs.setString(keyUserEmail, user['email']);
    await prefs.setString(keyBloodType, user['bloodType']);
    await prefs.setBool(keyIsLoggedIn, true);
  }

  static Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return null;
    return {
      'id': prefs.getInt(keyUserId),
      'name': prefs.getString(keyUserName),
      'email': prefs.getString(keyUserEmail),
      'bloodType': prefs.getString(keyBloodType),
    };
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }
}
