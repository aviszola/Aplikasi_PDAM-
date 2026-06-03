// lib/models/login_response.dart
class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final String? role;

  LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.role,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: json['token'],
      role: json['role'], // Bernilai "ADMIN" atau "CUSTOMER"
    );
  }
}