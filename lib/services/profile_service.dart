// lib/services/profile_service.dart

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukl/models/profileResponse.dart';
import 'api.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ProfileService {
  final Dio _dio = ApiConfig.getDio();

  /// Mengambil data profil user yang sedang login (Admin atau Customer)
  Future<ProfileResponse> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? role = prefs.getString('role');

      String endpoint = '/admins/me';
      if (role == 'CUSTOMER') {
        endpoint = '/customers/me';
      }

      final response = await _dio.get(endpoint);

      return ProfileResponse.fromJson(response.data);
    } on DioException catch (e) {
      String message = 'Gagal mengambil data profil';
      if (e.response != null && e.response?.data is Map) {
        message = e.response?.data['message'] ?? message;
      } else if (e.message != null) {
        message = e.message!;
      }
      throw ApiException(message);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
