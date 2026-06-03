// lib/services/customer_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/custumermodel.dart';
import 'api.dart';

class CustomerService {
  final Dio _dio = ApiConfig.getDio();

  /// Register customer baru (hanya bisa diakses oleh ADMIN)
  /// Mengembalikan Map dengan key: success (bool), message (String), statusCode (int?)
  Future<Map<String, dynamic>> registerCustomer(
    CustomerRegisterModel customerData,
  ) async {
    try {
      final response = await _dio.post(
        '/customers',
        data: customerData.toJson(),
      );

      // Jika sukses (status code 200 atau 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Registrasi Customer Sukses: ${response.data}');
        return {
          'success': true,
          'message':
              response.data['message'] ?? 'Customer berhasil ditambahkan',
          'statusCode': response.statusCode,
        };
      } else {
        // Fallback jika status code tidak terduga
        return {
          'success': false,
          'message': response.data['message'] ?? 'Registrasi gagal',
          'statusCode': response.statusCode,
        };
      }
    } on DioException catch (e) {
      // Tangani error dari Dio
      final statusCode = e.response?.statusCode;
      String message =
          (e.response?.data is Map ? e.response?.data['message'] : null) ??
          e.message;

      // Tambahkan pesan spesifik untuk kode error umum
      if (statusCode == 409) {
        message = 'Username sudah terdaftar, gunakan username lain';
      } else if (statusCode == 404) {
        message = 'Layanan tidak ditemukan. Pastikan service_id valid.';
      } else if (statusCode == 401 || statusCode == 403) {
        message =
            'Anda tidak memiliki akses. Login sebagai admin terlebih dahulu.';
      }

      debugPrint(
        '❌ Error registrasi customer: $message (statusCode: $statusCode}',
      );
      return {'success': false, 'message': message, 'statusCode': statusCode};
    } catch (e) {
      debugPrint('❌ Error tak terduga: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan pada aplikasi: $e',
        'statusCode': null,
      };
    }
  }

  /// Mengambil detail customer berdasarkan ID (hanya bisa diakses oleh ADMIN)
  Future<Map<String, dynamic>> getCustomerById(String id) async {
    try {
      final response = await _dio.get('/customers/$id');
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

  /// Mengupdate data customer (hanya bisa diakses oleh ADMIN)
  Future<Map<String, dynamic>> updateCustomer(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.patch('/customers/$id', data: data);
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

  /// Menghapus customer berdasarkan ID (hanya bisa diakses oleh ADMIN)
  Future<Map<String, dynamic>> deleteCustomer(String id) async {
    try {
      final response = await _dio.delete('/customers/$id');
      return response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : {'success': true, 'message': 'Customer berhasil dihapus'};
    } on DioException catch (e) {
      // Tangkap pesan dari backend
      final serverMsg =
          e.response?.data?['message']?.toString() ?? e.message ?? '';

      // Deteksi foreign key constraint violation (masih punya tagihan/pembayaran)
      if (serverMsg.contains('Foreign key constraint') ||
          serverMsg.contains('foreign key') ||
          serverMsg.contains('delete') && serverMsg.contains('customer_id')) {
        return {
          'success': false,
          'message':
              'Customer tidak dapat dihapus karena masih memiliki tagihan atau pembayaran terkait. Hapus semua tagihan customer ini terlebih dahulu.',
        };
      }

      return {
        'success': false,
        'message': serverMsg.isNotEmpty
            ? serverMsg
            : 'Gagal menghapus customer',
      };
    }
  }

  /// Mengambil semua customer (hanya bisa diakses oleh ADMIN)
  Future<Map<String, dynamic>> getAllCustomers() async {
    try {
      final response = await _dio.get('/customers');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final rawData = response.data['data'];
        final List<dynamic> dataList;
        if (rawData is List) {
          dataList = rawData;
        } else if (rawData is Map<String, dynamic>) {
          dataList = [rawData];
        } else {
          dataList = [];
        }
        return {
          'success': true,
          'data': dataList,
          'count': response.data['count'] ?? dataList.length,
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal memuat customer',
        'data': [],
        'count': 0,
      };
    } on DioException catch (e) {
      final message =
          (e.response?.data is Map ? e.response?.data['message'] : null) ??
          e.message;
      return {'success': false, 'message': message, 'data': [], 'count': 0};
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
        'data': [],
        'count': 0,
      };
    }
  }
}
