import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider {
  static const String _keyUsername = 'username';
  static const String _keyPassword = 'password';
  static const String _keyLoggedIn = 'is_logged_in';

  /// Simpan akun baru (Register)
  static Future<bool> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    // Cek apakah username sudah terdaftar
    final existing = prefs.getString(_keyUsername);
    if (existing != null && existing == username) {
      return false; // Username sudah ada
    }

    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
    return true;
  }

  /// Verifikasi login
  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final savedUsername = prefs.getString(_keyUsername);
    final savedPassword = prefs.getString(_keyPassword);

    if (savedUsername == username && savedPassword == password) {
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString('current_user', username);
      return true;
    }
    return false;
  }

  /// Ambil username yang sedang login
  static Future<String> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_user') ?? 'User';
  }

  /// Cek apakah sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove('current_user');
  }
}
