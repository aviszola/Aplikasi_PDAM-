// lib/services/payment_service.dart

import 'package:dio/dio.dart';
import '../models/payment_model.dart';
import 'api.dart';

class PaymentService {
  final Dio _dio = ApiConfig.getDio();

  /// Mengambil semua data pembayaran (Hanya Admin - untuk verifikasi & dashboard)
  Future<PaymentListResponse> getAllPayments() async {
    try {
      final response = await _dio.get('/payments');
      return PaymentListResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentListResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentListResponse(
        success: false,
        data: [],
        message: 'Gagal memuat daftar pembayaran: ${e.message}',
      );
    }
  }

  /// Mengambil pembayaran milik customer login (Hanya Customer)
  Future<PaymentListResponse> getMyPayments() async {
    try {
      final response = await _dio.get('/payments/me');
      return PaymentListResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentListResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentListResponse(
        success: false,
        data: [],
        message: 'Gagal memuat riwayat pembayaran Anda: ${e.message}',
      );
    }
  }

  /// Mengambil detail pembayaran oleh ADMIN berdasarkan ID (Hanya Admin)
  Future<PaymentDetailResponse> getPaymentByIdAdmin(int id) async {
    try {
      final response = await _dio.get('/payments/$id');
      return PaymentDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentDetailResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentDetailResponse(
        success: false,
        message: 'Gagal mengambil detail pembayaran: ${e.message}',
      );
    }
  }

  /// Mengambil detail pembayaran milik CUSTOMER login berdasarkan ID
  Future<PaymentDetailResponse> getPaymentByIdCustomer(int id) async {
    try {
      final response = await _dio.get('/payments/me/$id');
      return PaymentDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentDetailResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentDetailResponse(
        success: false,
        message: 'Gagal mengambil detail pembayaran: ${e.message}',
      );
    }
  }

  /// Mendapatkan URL bukti pembayaran (PAYMENT PROOF IMAGE)
  String getPaymentProofUrl(String filename) {
    return '${ApiConfig.baseUrl}/payment-proof/$filename';
  }

  /// Mengunggah bukti pembayaran (Hanya Customer)
  /// Menggunakan multipart/form-data untuk mengirim file gambar
  Future<PaymentDetailResponse> uploadPayment({
    required int billId,
    required String filePath,
  }) async {
    try {
      final String fileName = filePath.split('/').last;
      final MultipartFile multipartFile = await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      );

      final FormData formData = FormData.fromMap({
        'bill_id': billId.toString(),
        'file': multipartFile,
      });

      final response = await _dio.post(
        '/payments',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      return PaymentDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentDetailResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentDetailResponse(
        success: false,
        message: 'Gagal mengunggah bukti pembayaran: ${e.message}',
      );
    }
  }

  /// Menyetujui Pembayaran (Hanya Admin)
  Future<PaymentDetailResponse> verifyAccepted(int paymentId) async {
    try {
      final response = await _dio.patch('/payments/$paymentId');
      return PaymentDetailResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null) {
        return PaymentDetailResponse.fromJson(e.response?.data ?? {});
      }
      return PaymentDetailResponse(
        success: false,
        message: 'Gagal menyetujui pembayaran: ${e.message}',
      );
    }
  }

  /// Menolak Pembayaran (Hanya Admin - menghapus data transaksi)
  Future<Map<String, dynamic>> verifyRejected(int paymentId) async {
    try {
      final response = await _dio.delete('/payments/$paymentId');
      return {
        'success': response.data['success'] ?? true,
        'message': response.data['message'] ?? 'Pembayaran berhasil ditolak',
        'data': response.data['data'],
      };
    } on DioException catch (e) {
      String errMsg = 'Gagal menolak pembayaran';
      if (e.response != null) {
        errMsg = e.response?.data['message'] ?? errMsg;
      }
      return {'success': false, 'message': errMsg};
    }
  }
}
