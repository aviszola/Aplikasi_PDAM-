import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _accessToken;

  String? get accessToken => _accessToken;

  Future<void> initTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('token');
    notifyListeners();
  }

  Future<void> refreshIfNeeded() async {
    // Di aplikasi ini token disimpan di SharedPreferences dan bertahan selama session
    if (_accessToken == null) {
      await initTokens();
    }
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    notifyListeners();
  }
}

