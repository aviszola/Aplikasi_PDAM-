// lib/services/auth_service.dart

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import '../models/registerResponse.dart';
import '../models/loginResponse.dart';
import 'package:ukl/models/profileResponse.dart';

class AuthService {
  // Mengambil konfigurasi dasar HTTP Client (Dio) yang membawa app-key otomatis
  final Dio _dio = ApiConfig.getDio();

  // ===========================================================================
  // SOAL NO 1: REGISTER ADMIN
  // ===========================================================================
  Future<RegisterResponse> registerAdmin({
    required String username,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final response = await _dio.post(
        '/admins',
        data: {
          'username': username,
          'password': password,
          'name': name,
          'phone': phone,
        },
      );

      // Mengubah JSON dari server menjadi objek Dart RegisterResponse
      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return RegisterResponse.fromJson(e.response?.data ?? {});
      }
      return RegisterResponse(
        success: false,
        message: 'Koneksi ke server gagal',
      );
    }
  }

  // ===========================================================================
  // SOAL NO 2: LOGIN AUTHENTICATION
  // ===========================================================================
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth',
        data: {'username': username, 'password': password},
      );

      final loginData = LoginResponse.fromJson(response.data);

      // Jika login berhasil, simpan token JWT dan role ke memori lokal HP
      if (loginData.success && loginData.token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', loginData.token!);
        await prefs.setString('role', loginData.role ?? 'CUSTOMER');
      }

      return loginData;
    } on DioException catch (e) {
      if (e.response != null) {
        return LoginResponse.fromJson(e.response?.data ?? {});
      }
      return LoginResponse(
        success: false,
        message: 'Username atau password salah',
      );
    }
  }

  // ===========================================================================
  // ADMIN CRUD: GET ALL ADMINS
  // ===========================================================================
  Future<Map<String, dynamic>> getAllAdmins({
    int page = 1,
    int quantity = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admins',
        queryParameters: {'page': page, 'quantity': quantity},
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

  // ===========================================================================
  // ADMIN CRUD: GET ADMIN BY ID
  // ===========================================================================
  Future<Map<String, dynamic>> getAdminById(String id) async {
    try {
      final response = await _dio.get('/admins/$id');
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

  // ===========================================================================
  // ADMIN CRUD: UPDATE ADMIN
  // ===========================================================================
  Future<Map<String, dynamic>> updateAdmin(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.patch('/admins/$id', data: data);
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

  // ===========================================================================
  // ADMIN CRUD: DELETE ADMIN
  // ===========================================================================
  Future<Map<String, dynamic>> deleteAdmin(String id) async {
    try {
      final response = await _dio.delete('/admins/$id');
      return response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : {'success': true, 'message': 'Admin berhasil dihapus'};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ?? e.message,
      };
    }
  }

  // ===========================================================================
  // SOAL NO 3: PROFILE GETME (AMBIL DATA PROFIL)
  // ===========================================================================
  Future<ProfileResponse> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Membaca data role yang tersimpan di HP waktu login (ADMIN / CUSTOMER)
      final String? role = prefs.getString('role');

      // Menentukan alamat endpoint API secara dinamis berdasarkan role user
      String endpoint = '/admins/me';
      if (role == 'CUSTOMER') {
        endpoint = '/customers/me';
      }

      // Mengirim request HTTP GET ke server dengan token yang terpasang otomatis via Interceptor
      final response = await _dio.get(endpoint);

      // Mengubah JSON profil menjadi objek Dart ProfileResponse
      return ProfileResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return ProfileResponse.fromJson(e.response?.data ?? {});
      }
      return ProfileResponse(
        success: false,
        message: 'Gagal mengambil data profil',
      );
    }
  }
}
