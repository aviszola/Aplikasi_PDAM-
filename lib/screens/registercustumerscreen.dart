// lib/screens/register_customer_screen.dart
// Halaman untuk customer mendaftar sendiri (tanpa perlu login admin)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../screens/loginscreen.dart';
import '../screens/roleselection.dart';
import '../services/custumerService.dart';
import '../services/pdam_service.dart';
import '../models/custumermodel.dart';

class RegisterCustomerScreen extends StatefulWidget {
  final bool fromAdmin;
  const RegisterCustomerScreen({super.key, this.fromAdmin = false});

  @override
  State<RegisterCustomerScreen> createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends State<RegisterCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _customerNumberController =
      TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String? _selectedServiceId;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final CustomerService _customerService = CustomerService();
  final PdamService _pdamService = PdamService();
  Map<String, String> _serviceOptions = {};
  bool _isLoadingServices = true;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    try {
      final response = await _pdamService.getAllServices();
      if (response.success) {
        setState(() {
          _serviceOptions = {
            for (var s in response.data)
              s.id.toString(): '${s.name} (Rp${s.price}/m³)',
          };
          _isLoadingServices = false;
        });
      } else {
        setState(() {
          _serviceOptions = {'1302': 'Layanan Tetap (Rp2500/m³, 40-100 m³)'};
          _isLoadingServices = false;
        });
      }
    } catch (_) {
      setState(() {
        _serviceOptions = {'1302': 'Layanan Tetap (Rp2500/m³, 40-100 m³)'};
        _isLoadingServices = false;
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _customerNumberController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showSuccessDialog() async {
    const Color successGreen = Color(0xFF17B26A);
    const Color secondaryText = Color(0xFF64748B);
    final media = MediaQuery.of(context);
    final double shortestSide = media.size.shortestSide;

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Registrasi berhasil',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: shortestSide < 380
                  ? media.size.width - 48
                  : media.size.width * 0.78,
              padding: EdgeInsets.symmetric(
                horizontal: shortestSide < 380 ? 20 : 26,
                vertical: shortestSide < 380 ? 28 : 36,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  shortestSide < 380 ? 26 : 30,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 28,
                    spreadRadius: 0,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: shortestSide < 380 ? 84 : 92,
                    height: shortestSide < 380 ? 84 : 92,
                    decoration: BoxDecoration(
                      color: successGreen.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: successGreen,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: successGreen.withValues(alpha: 0.28),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: shortestSide < 380 ? 30 : 34,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: shortestSide < 380 ? 18 : 24),
                  Text(
                    'Registrasi Berhasil!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: shortestSide < 380 ? 20 : 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: shortestSide < 380 ? 10 : 14),
                  Text(
                    'Akun customer telah dibuat. Silakan login menggunakan username dan password Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: shortestSide < 380 ? 13.5 : 14,
                      color: secondaryText,
                    ),
                  ),
                  SizedBox(height: shortestSide < 380 ? 22 : 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (widget.fromAdmin) {
                          // Admin flow — pop back to admin dashboard
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Login Sekarang',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.93, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServiceId == null) {
      _showSnackBar('Pilih layanan terlebih dahulu', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final customerData = CustomerRegisterModel(
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        customerNumber: _customerNumberController.text.trim(),
        name: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        serviceId: int.parse(_selectedServiceId!),
      );

      final result = await _customerService.registerCustomer(customerData);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        await _showSuccessDialog();
      } else {
        _showSnackBar(result['message'] ?? 'Registrasi gagal', Colors.red);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Terjadi kesalahan: $e', Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E3A8A)),
          onPressed: () {
            if (widget.fromAdmin) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const RoleSelectionScreen(),
                ),
              );
            }
          },
        ),
        title: const Text(
          'Daftar Customer',
          style: TextStyle(
            color: Color(0xFF1E3A8A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'CUSTOMER',
              style: TextStyle(
                color: Color(0xFF15803D),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionHeader('INFORMASI AKUN'),
                  const SizedBox(height: 16),
                  _buildFieldLabel('Username'),
                  TextFormField(
                    controller: _usernameController,
                    decoration: _buildInputDecoration(
                      hint: 'Masukkan username',
                      icon: Icons.person_outline,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Username wajib' : null,
                  ),
                  const SizedBox(height: 20),
                  _buildFieldLabel('Password'),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _buildInputDecoration(
                      hint: 'Masukkan password',
                      icon: Icons.lock_outline,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Password wajib' : null,
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 24),
                  _buildSectionHeader('DATA PELANGGAN'),
                  const SizedBox(height: 16),
                  _buildFieldLabel('NIK (16 digit)'),
                  TextFormField(
                    controller: _customerNumberController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    decoration: _buildInputDecoration(
                      hint: '16 digit NIK',
                      icon: Icons.badge_outlined,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'NIK wajib';
                      if (v.length != 16) return 'NIK harus 16 digit';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildFieldLabel('Nama Lengkap'),
                  TextFormField(
                    controller: _fullNameController,
                    decoration: _buildInputDecoration(
                      hint: 'Nama sesuai KTP',
                      icon: Icons.assignment_ind,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Nama wajib' : null,
                  ),
                  const SizedBox(height: 20),
                  _buildFieldLabel('No. Telepon'),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _buildInputDecoration(
                      hint: '08xxxxxxxxxx',
                      icon: Icons.phone_outlined,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Telepon wajib' : null,
                  ),
                  const SizedBox(height: 20),
                  _buildFieldLabel('Pilih Layanan'),
                  _isLoadingServices
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: const [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF007DF1),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Memuat daftar layanan...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          value: _selectedServiceId,
                          isExpanded: true,
                          decoration: _buildInputDecoration(
                            hint: 'Pilih layanan',
                            icon: Icons.opacity,
                          ),
                          items: _serviceOptions.entries.map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => _selectedServiceId = value),
                          validator: (v) => v == null ? 'Pilih layanan' : null,
                        ),
                  const SizedBox(height: 20),
                  _buildFieldLabel('Alamat Lengkap'),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: _buildInputDecoration(
                      hint: 'Alamat rumah',
                      icon: Icons.map_outlined,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Alamat wajib' : null,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Daftar Sekarang',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.person_add),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: Color(0xFF007DF1),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Row(
    children: [
      Container(width: 4, height: 20, color: const Color(0xFF007DF1)),
      const SizedBox(width: 10),
      Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF64748B),
        ),
      ),
    ],
  );
  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Color(0xFF64748B),
      ),
    ),
  );

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF64748B)),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF007DF1), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
