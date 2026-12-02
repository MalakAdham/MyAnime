
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _accountsKey = 'accounts';
  static const String _currentUserKey = 'currentUser';

  static Future<String?> signUp(
    String username,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = prefs.getStringList(_accountsKey) ?? [];

    for (final account in accounts) {
      final parts = account.split('|');

      if (parts.length == 2 && parts[0] == username) {
        return 'Username already exists';
      }
    }

    accounts.add('$username|$password');

    await prefs.setStringList(_accountsKey, accounts);
    await prefs.setString(_currentUserKey, username);

    return null;
  }

  static Future<String?> login(
    String username,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = prefs.getStringList(_accountsKey) ?? [];

    for (final account in accounts) {
      final parts = account.split('|');

      if (parts.length == 2 &&
          parts[0] == username &&
          parts[1] == password) {
        await prefs.setString(_currentUserKey, username);
        return null;
      }
    }

    return 'Wrong username or password';
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }
}

// Tracks the authentication state of the application.
class AuthController extends ChangeNotifier {
  String? currentUser;

  Future<void> initialize() async {
    currentUser = await AuthService.getCurrentUser();
  }

  Future<String?> login(String username, String password) async {
    final result = await AuthService.login(username, password);

    if (result == null) {
      currentUser = username;
      notifyListeners();
    }

    return result;
  }

  Future<String?> signUp(String username, String password) async {
    final result = await AuthService.signUp(username, password);

    if (result == null) {
      currentUser = username;
      notifyListeners();
    }

    return result;
  }

  Future<void> logout() async {
    await AuthService.logout();
    currentUser = null;
    notifyListeners();
  }
}

final authController = AuthController();
