// lib/models/profileResponse.dart

import 'service_model.dart';

class ProfileResponse {
  final bool success;
  final String message;
  final ProfileData? data;

  ProfileResponse({required this.success, required this.message, this.data});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProfileData.fromJson(json['data']) : null,
    );
  }
}

class ProfileData {
  final int id;
  final String name;
  final String phone;
  final UserAccount? user;
  final String? customerNumber;
  final String? address;
  final ServiceModel? service;

  ProfileData({
    required this.id,
    required this.name,
    required this.phone,
    this.user,
    this.customerNumber,
    this.address,
    this.service,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      user: json['user'] != null ? UserAccount.fromJson(json['user']) : null,
      customerNumber: json['customer_number'],
      address: json['address'],
      service: json['service'] != null ? ServiceModel.fromJson(json['service']) : null,
    );
  }
}

class UserAccount {
  final String username;
  final String role;

  UserAccount({required this.username, required this.role});

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      username: json['username'] ?? '',
      role: json['role'] ?? '',
    );
  }
}