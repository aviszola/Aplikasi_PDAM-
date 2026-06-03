// lib/services/pdam_service.dart

import 'package:dio/dio.dart';
import '../models/service_model.dart';
import 'api.dart';

class PdamService {
  final Dio _dio = ApiConfig.getDio();

  /// Mengambil semua paket layanan PDAM yang tersedia (Admin / Customer)
  Future<ServiceListResponse> getAllServices() async {
    try {
      final response = await _dio.get('/services');
      return ServiceListResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return ServiceListResponse.fromJson(e.response?.data ?? {});
      }
      return ServiceListResponse(
        success: false,
        data: [],
        count: 0,
        message: 'Gagal menghubungi server: ${e.message}',
      );
    }
  }

  /// Mengambil detail layanan PDAM berdasarkan ID
  Future<ServiceDetailResponse> getServiceById(int id) async {
    try {
      final response = await _dio.get('/services/$id');
      return ServiceDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return ServiceDetailResponse.fromJson(e.response?.data ?? {});
      }
      return ServiceDetailResponse(
        success: false,
        message: 'Gagal mengambil detail layanan: ${e.message}',
      );
    }
  }

  /// Membuat paket layanan baru (Hanya Admin)
  Future<ServiceDetailResponse> createService({
    required String name,
    required String minUsage,
    required String maxUsage,
    required String price,
  }) async {
    try {
      final response = await _dio.post(
        '/services',
        data: {
          'name': name,
          'min_usage': int.tryParse(minUsage) ?? 0,
          'max_usage': int.tryParse(maxUsage) ?? 0,
          'price': int.tryParse(price) ?? 0,
        },
      );
      return ServiceDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return ServiceDetailResponse.fromJson(e.response?.data ?? {});
      }
      return ServiceDetailResponse(
        success: false,
        message: 'Gagal membuat layanan: ${e.message}',
      );
    }
  }

  /// Mengupdate sebagian data paket layanan (Hanya Admin)
  Future<ServiceDetailResponse> updateService(
    int id, {
    String? name,
    String? minUsage,
    String? maxUsage,
    String? price,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (name != null) body['name'] = name;
      if (minUsage != null) body['min_usage'] = int.tryParse(minUsage) ?? 0;
      if (maxUsage != null) body['max_usage'] = int.tryParse(maxUsage) ?? 0;
      if (price != null) body['price'] = int.tryParse(price) ?? 0;

      final response = await _dio.patch('/services/$id', data: body);
      return ServiceDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return ServiceDetailResponse.fromJson(e.response?.data ?? {});
      }
      return ServiceDetailResponse(
        success: false,
        message: 'Gagal memperbarui layanan: ${e.message}',
      );
    }
  }

  /// Menghapus paket layanan berdasarkan ID (Hanya Admin)
  Future<Map<String, dynamic>> deleteService(int id) async {
    try {
      final response = await _dio.delete('/services/$id');
      return {
        'success': response.data['success'] ?? true,
        'message': response.data['message'] ?? 'Layanan berhasil dihapus',
      };
    } on DioException catch (e) {
      String errMsg = 'Gagal menghapus layanan';
      if (e.response != null) {
        errMsg = e.response!.data['message'] ?? errMsg;
      }
      return {'success': false, 'message': errMsg};
    }
  }
}
