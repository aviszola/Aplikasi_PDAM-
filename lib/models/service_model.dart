// lib/models/service_model.dart

class ServiceModel {
  final int id;
  final String name;
  final String minUsage;
  final String maxUsage;
  final String price;
  final String? ownerToken;
  final String? createdAt;
  final String? updatedAt;

  ServiceModel({
    required this.id,
    required this.name,
    required this.minUsage,
    required this.maxUsage,
    required this.price,
    this.ownerToken,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      minUsage: json['min_usage']?.toString() ?? '0',
      maxUsage: json['max_usage']?.toString() ?? '0',
      price: json['price']?.toString() ?? '0',
      ownerToken: json['owner_token'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'min_usage': minUsage,
    'max_usage': maxUsage,
    'price': price,
    if (ownerToken != null) 'owner_token': ownerToken,
    if (createdAt != null) 'createdAt': createdAt,
    if (updatedAt != null) 'updatedAt': updatedAt,
  };

  // Helper getters to parse numeric values safely
  double get priceDouble => double.tryParse(price) ?? 0.0;
  int get minUsageInt => int.tryParse(minUsage) ?? 0;
  int get maxUsageInt => int.tryParse(maxUsage) ?? 0;
}

class ServiceListResponse {
  final bool success;
  final List<ServiceModel> data;
  final int count;
  final String message;

  ServiceListResponse({
    required this.success,
    required this.data,
    required this.count,
    required this.message,
  });

  factory ServiceListResponse.fromJson(Map<String, dynamic> json) {
    List<ServiceModel> items = [];
    final data = json['data'];
    if (data is List) {
      items = data.map((e) => ServiceModel.fromJson(e)).toList();
    } else if (data is Map<String, dynamic>) {
      // Handle case where API returns single object instead of list
      items = [ServiceModel.fromJson(data)];
    }
    return ServiceListResponse(
      success: json['success'] ?? false,
      data: items,
      count: json['count'] ?? items.length,
      message: json['message'] ?? '',
    );
  }
}

class ServiceDetailResponse {
  final bool success;
  final ServiceModel? data;
  final String message;

  ServiceDetailResponse({
    required this.success,
    this.data,
    required this.message,
  });

  factory ServiceDetailResponse.fromJson(Map<String, dynamic> json) {
    return ServiceDetailResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? ServiceModel.fromJson(json['data']) : null,
      message: json['message'] ?? '',
    );
  }
}
