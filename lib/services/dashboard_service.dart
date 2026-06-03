// lib/services/dashboard_service.dart

import 'package:dio/dio.dart';
import 'api.dart';

class DashboardService {
  final Dio _dio = ApiConfig.getDio();

  /// Mengambil rangkuman data statistik untuk Dashboard Admin
  /// Memanggil 3 endpoint secara paralel (concurrently) menggunakan Future.wait
  Future<Map<String, dynamic>> getAdminDashboardData() async {
    try {
      final List<Response> results = await Future.wait([
        _dio.get('/customers'),
        _dio.get('/payments'),
        _dio.get('/services'),
      ]);

      // 1. Jumlah Customer (Ambil dari properti count)
      final int customerCount = results[0].data['count'] ?? 0;

      // 2. Jumlah Pembayaran belum diverifikasi (Filter data verified === false)
      final data = results[1].data['data'];
      final List paymentsList;
      if (data is List) {
        paymentsList = data;
      } else if (data is Map<String, dynamic>) {
        paymentsList = [data];
      } else {
        paymentsList = [];
      }
      final int unverifiedPaymentCount = paymentsList.where((payment) {
        final verified = payment['verified'];
        return verified == false || verified == 0 || verified == 'false';
      }).length;

      // 3. Jumlah Layanan (Ambil dari properti count)
      final int serviceCount = results[2].data['count'] ?? 0;

      return {
        'success': true,
        'customer_count': customerCount,
        'unverified_payment_count': unverifiedPaymentCount,
        'service_count': serviceCount,
        'message': 'Data dashboard berhasil dimuat',
      };
    } on DioException catch (e) {
      // Jika terjadi error pada salah satu endpoint
      int customerCount = 0;
      int unverifiedPaymentCount = 0;
      int serviceCount = 0;

      // Berusaha membaca data secara individual jika Future.wait gagal total
      try {
        final custRes = await _dio.get('/customers');
        customerCount = custRes.data['count'] ?? 0;
      } catch (_) {}

      try {
        final payRes = await _dio.get('/payments');
        final payData = payRes.data['data'];
        final List list;
        if (payData is List) {
          list = payData;
        } else if (payData is Map<String, dynamic>) {
          list = [payData];
        } else {
          list = [];
        }
        unverifiedPaymentCount = list
            .where((p) => p['verified'] == false || p['verified'] == 0)
            .length;
      } catch (_) {}

      try {
        final servRes = await _dio.get('/services');
        serviceCount = servRes.data['count'] ?? 0;
      } catch (_) {}

      return {
        'success': true, // Tetap return true dengan data parsial
        'customer_count': customerCount,
        'unverified_payment_count': unverifiedPaymentCount,
        'service_count': serviceCount,
        'message': 'Data dashboard dimuat dengan kendala koneksi: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'customer_count': 0,
        'unverified_payment_count': 0,
        'service_count': 0,
        'message': 'Terjadi kesalahan sistem: $e',
      };
    }
  }
}
