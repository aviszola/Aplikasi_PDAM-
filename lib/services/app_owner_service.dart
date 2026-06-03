// lib/services/app_owner_service.dart
import 'package:dio/dio.dart';
import 'api.dart';

class AppOwnerService {
  final Dio _dio = ApiConfig.getDio();

  /// POST /app-owners — Register app owner baru
  Future<Map<String, dynamic>> registerOwner(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/app-owners', data: data);
      return response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ?? e.message,
      };
    }
  }

  /// POST /app-owners/auth — Login app owner (mendapatkan owner_token / app-key)
  Future<Map<String, dynamic>> loginOwner({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/app-owners/auth',
        data: {'email': email, 'password': password},
      );
      return response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ?? e.message,
      };
    }
  }
}
