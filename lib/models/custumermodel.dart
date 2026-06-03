// lib/models/customer_register_model.dart
class CustomerRegisterModel {
  final String username;
  final String password;
  final String customerNumber;
  final String name;
  final String phone;
  final String address;
  final int serviceId;

  CustomerRegisterModel({
    required this.username,
    required this.password,
    required this.customerNumber,
    required this.name,
    required this.phone,
    required this.address,
    required this.serviceId,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'customer_number': customerNumber,
    'name': name,
    'phone': phone,
    'address': address,
    'service_id': serviceId,
  };
}
