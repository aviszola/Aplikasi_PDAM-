// lib/services/bill_service.dart

import 'package:dio/dio.dart';
import '../models/bill_model.dart';
import 'api.dart';

class BillService {
  final Dio _dio = ApiConfig.getDio();

  /// Mengambil seluruh daftar tagihan (Hanya Admin)
  Future<BillListResponse> getAllBills() async {
    try {
      final response = await _dio.get('/bills');
      return BillListResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillListResponse.fromJson(e.response?.data ?? {});
      }
      return BillListResponse(
        success: false,
        data: [],
        message: 'Gagal memuat tagihan: ${e.message}',
      );
    }
  }

  /// Mengambil tagihan milik customer yang sedang login (Hanya Customer)
  Future<BillListResponse> getMyBills() async {
    try {
      final response = await _dio.get('/bills/me');
      return BillListResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillListResponse.fromJson(e.response?.data ?? {});
      }
      return BillListResponse(
        success: false,
        data: [],
        message: 'Gagal memuat tagihan Anda: ${e.message}',
      );
    }
  }

  /// Mengambil detail tagihan ADMIN berdasarkan ID
  Future<BillDetailResponse> getBillById(int id) async {
    try {
      final response = await _dio.get('/bills/$id');
      return BillDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillDetailResponse.fromJson(e.response?.data ?? {});
      }
      return BillDetailResponse(
        success: false,
        message: 'Gagal mengambil detail tagihan: ${e.message}',
      );
    }
  }

  /// Mengambil detail tagihan milik CUSTOMER login berdasarkan ID
  Future<BillDetailResponse> getBillByIdCustomer(int id) async {
    try {
      final response = await _dio.get('/bills/me/$id');
      return BillDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillDetailResponse.fromJson(e.response?.data ?? {});
      }
      return BillDetailResponse(
        success: false,
        message: 'Gagal mengambil detail tagihan Anda: ${e.message}',
      );
    }
  }

  /// Cek apakah tagihan untuk customer + bulan + tahun sudah ada
  Future<bool> isBillExists(int customerId, int month, int year) async {
    try {
      final response = await _dio.get(
        '/bills',
        queryParameters: {'customer_id': customerId},
      );
      if (response.statusCode == 200 && response.data['data'] is List) {
        final bills = response.data['data'] as List;
        for (final b in bills) {
          if (b['month'] == month && b['year'] == year) {
            return true;
          }
        }
      }
    } catch (_) {}
    return false;
  }

  /// Membuat tagihan baru untuk pelanggan tertentu (Hanya Admin)
  Future<BillDetailResponse> createBill({
    required int customerId,
    required int month,
    required int year,
    required String measurementNumber,
    required int usageValue,
    double? price,
  }) async {
    try {
      final data = {
        'customer_id': customerId,
        'month': month,
        'year': year,
        'measurement_number': measurementNumber,
        'usage_value': usageValue,
      };
      // Kirim price agar backend menyimpan nilai yang sama dengan
      // perhitungan admin (usage * pricePerM3)
      // Gunakan int (dibulatkan) karena backend umumnya expect integer
      if (price != null) {
        data['price'] = price.round();
      }
      final response = await _dio.post('/bills', data: data);
      return BillDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillDetailResponse.fromJson(e.response?.data ?? {});
      }
      return BillDetailResponse(
        success: false,
        message: 'Gagal membuat tagihan: ${e.message}',
      );
    }
  }

  /// Memperbarui rincian tagihan (Hanya Admin)
  Future<BillDetailResponse> updateBill(
    int id, {
    int? month,
    int? year,
    String? measurementNumber,
    int? usageValue,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (month != null) body['month'] = month;
      if (year != null) body['year'] = year;
      if (measurementNumber != null)
        body['measurement_number'] = measurementNumber;
      if (usageValue != null) body['usage_value'] = usageValue;

      final response = await _dio.patch('/bills/$id', data: body);
      return BillDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return BillDetailResponse.fromJson(e.response?.data ?? {});
      }
      return BillDetailResponse(
        success: false,
        message: 'Gagal memperbarui tagihan: ${e.message}',
      );
    }
  }

  /// Menghapus tagihan berdasarkan ID (Hanya Admin)
  Future<Map<String, dynamic>> deleteBill(int id) async {
    try {
      final response = await _dio.delete('/bills/$id');
      return {
        'success': response.data['success'] ?? true,
        'message': response.data['message'] ?? 'Tagihan berhasil dihapus',
      };
    } on DioException catch (e) {
      String errMsg = 'Gagal menghapus tagihan';
      if (e.response != null) {
        errMsg = e.response!.data['message'] ?? errMsg;
      }
      return {'success': false, 'message': errMsg};
    }
  }
}
