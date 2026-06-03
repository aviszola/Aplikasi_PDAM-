// lib/models/payment_model.dart

class PaymentModel {
  final int id;
  final int billId;
  final String? paymentDate;
  final bool verified;
  final double totalAmount;
  final String? paymentProof;
  final Map<String, dynamic>? bill;

  PaymentModel({
    required this.id,
    required this.billId,
    this.paymentDate,
    required this.verified,
    required this.totalAmount,
    this.paymentProof,
    this.bill,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] ?? 0,
      billId: json['bill_id'] ?? 0,
      paymentDate: json['payment_date'],
      verified: json['verified'] ?? false,
      totalAmount:
          double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      paymentProof: json['payment_proof'],
      bill: json['bill'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bill_id': billId,
    'payment_date': paymentDate,
    'verified': verified,
    'total_amount': totalAmount,
    'payment_proof': paymentProof,
  };
}

class PaymentListResponse {
  final bool success;
  final List<PaymentModel> data;
  final String message;

  PaymentListResponse({
    required this.success,
    required this.data,
    required this.message,
  });

  factory PaymentListResponse.fromJson(Map<String, dynamic> json) {
    List<PaymentModel> items = [];
    final data = json['data'];
    if (data is List) {
      items = data.map((e) => PaymentModel.fromJson(e)).toList();
    } else if (data is Map<String, dynamic>) {
      // Handle case where API returns single object instead of list
      items = [PaymentModel.fromJson(data)];
    }
    return PaymentListResponse(
      success: json['success'] ?? false,
      data: items,
      message: json['message'] ?? '',
    );
  }
}

class PaymentDetailResponse {
  final bool success;
  final PaymentModel? data;
  final String message;

  PaymentDetailResponse({
    required this.success,
    this.data,
    required this.message,
  });

  factory PaymentDetailResponse.fromJson(Map<String, dynamic> json) {
    return PaymentDetailResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? PaymentModel.fromJson(json['data']) : null,
      message: json['message'] ?? '',
    );
  }
}
