// data/storage/storage_helper.dart

import 'package:shared_preferences/shared_preferences.dart';



class StorageHelper {
  static const _keyUserId = 'userId';

  /// Saves the user ID to local storage upon successful login/signup.
  static Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
  }

  /// Retrieves the stored user ID to restore the session upon app launch.
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  /// Clears the user ID upon logout.
  static Future<void> clearUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
  }
}