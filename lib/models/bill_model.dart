// lib/models/bill_model.dart

import 'service_model.dart';

class BillModel {
  final int id;
  final int customerId;
  final int? adminId;
  final int month;
  final int year;
  final String? measurementNumber;
  final int usageValue;
  final double price;
  final bool paid;
  final int? serviceId;

  // Relasi
  final ServiceModel? service;
  final Map<String, dynamic>? customer;
  final Map<String, dynamic>? admin;
  final List<dynamic>? payments;

  BillModel({
    required this.id,
    required this.customerId,
    this.adminId,
    required this.month,
    required this.year,
    this.measurementNumber,
    required this.usageValue,
    required this.price,
    required this.paid,
    this.serviceId,
    this.service,
    this.customer,
    this.admin,
    this.payments,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'] ?? 0,
      customerId: json['customer_id'] ?? 0,
      adminId: json['admin_id'],
      month: json['month'] ?? 1,
      year: json['year'] ?? 2026,
      measurementNumber: json['measurement_number']?.toString(),
      usageValue: json['usage_value'] ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      paid: json['paid'] ?? false,
      serviceId: json['service_id'],
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
      customer: json['customer'],
      admin: json['admin'],
      payments: json['payments'] is List
          ? json['payments']
          : (json['payments'] != null ? [json['payments']] : null),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer_id': customerId,
    'admin_id': adminId,
    'month': month,
    'year': year,
    'measurement_number': measurementNumber,
    'usage_value': usageValue,
    'price': price,
    'paid': paid,
    'service_id': serviceId,
  };

  /// Menghitung ulang harga berdasarkan tarif layanan dan pemakaian.
  /// Ini yang dipakai untuk ditampilkan ke customer karena backend
  /// mungkin menghitung harga berbeda dari input admin.
  double get calculatedPrice {
    if (service != null) {
      final tariff = service!.priceDouble;
      if (tariff > 0) {
        return usageValue * tariff;
      }
    }
    return price;
  }

  /// Cek apakah tagihan memiliki pembayaran yang belum diverifikasi
  bool get hasPendingPayment {
    if (payments == null || payments!.isEmpty) return false;
    for (final p in payments!) {
      if (p is Map) {
        final verified = p['verified'];
        if (verified == false || verified == 0) return true;
      }
    }
    return false;
  }

  /// Status label untuk ditampilkan ke user
  /// Prioritas: Menunggu Verifikasi > Lunas > Belum Bayar
  /// Karena backend kadang set paid=true meski payment belum diverifikasi
  String get statusLabel {
    if (hasPendingPayment) return 'MENUNGGU VERIFIKASI';
    if (paid) return 'LUNAS';
    return 'BELUM BAYAR';
  }

  String get monthName {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return 'Bulan $month';
  }
}

class BillListResponse {
  final bool success;
  final List<BillModel> data;
  final String message;

  BillListResponse({
    required this.success,
    required this.data,
    required this.message,
  });

  factory BillListResponse.fromJson(Map<String, dynamic> json) {
    List<BillModel> items = [];
    final data = json['data'];
    if (data is List) {
      items = data.map((e) => BillModel.fromJson(e)).toList();
    } else if (data is Map<String, dynamic>) {
      // Handle case where API returns single object instead of list
      items = [BillModel.fromJson(data)];
    }
    return BillListResponse(
      success: json['success'] ?? false,
      data: items,
      message: json['message'] ?? '',
    );
  }
}

class BillDetailResponse {
  final bool success;
  final BillModel? data;
  final String message;

  BillDetailResponse({required this.success, this.data, required this.message});

  factory BillDetailResponse.fromJson(Map<String, dynamic> json) {
    return BillDetailResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? BillModel.fromJson(json['data']) : null,
      message: json['message'] ?? '',
    );
  }
}
