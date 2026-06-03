import 'package:flutter/material.dart';
import 'package:ukl/services/profile_service.dart';
import '../models/profileresponse.dart';

import 'auth_provider.dart';

enum ProfileStatus { idle, loading, success, error }

class ProfileProvider with ChangeNotifier {
  final ProfileService _service = ProfileService();
  final AuthProvider authProvider;

  ProfileProvider({required this.authProvider});

  ProfileResponse? _profile;
  ProfileStatus _status = ProfileStatus.idle;
  String? _errorMessage;

  ProfileResponse? get profile => _profile;
  ProfileStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile() async {
    _status = ProfileStatus.loading;
    notifyListeners();
    try {
      await authProvider.refreshIfNeeded();
      final token = authProvider.accessToken;
      if (token == null) throw Exception('No access token');
      final data = await _service.getProfile();
      _profile = data as ProfileResponse?;
      _status = ProfileStatus.success;
    } on ApiException catch (e) {
      _status = ProfileStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = ProfileStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }
}
