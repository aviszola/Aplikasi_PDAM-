import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/payment_service.dart';
import '../screens/customer/success_payment_screen.dart';

class UploadPaymentSheet extends StatefulWidget {
  final int billId;
  final String billLabel;
  final String customerName;
  final String monthYear;
  final double totalBill;
  final PaymentService paymentService;
  final VoidCallback onSuccess;

  const UploadPaymentSheet({
    super.key,
    required this.billId,
    required this.billLabel,
    required this.customerName,
    required this.monthYear,
    required this.totalBill,
    required this.paymentService,
    required this.onSuccess,
  });

  static void show(
    BuildContext context, {
    required int billId,
    required String billLabel,
    required String customerName,
    required String monthYear,
    required double totalBill,
    required PaymentService paymentService,
    required VoidCallback onSuccess,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UploadPaymentSheet(
        billId: billId,
        billLabel: billLabel,
        customerName: customerName,
        monthYear: monthYear,
        totalBill: totalBill,
        paymentService: paymentService,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<UploadPaymentSheet> createState() => _UploadPaymentSheetState();
}

class _UploadPaymentSheetState extends State<UploadPaymentSheet> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (file != null && mounted) setState(() => _selectedFile = file);
    } catch (e) {
      if (mounted) _showError('Gagal memilih file: $e');
    }
  }

  Future<void> _submit() async {
    if (_selectedFile == null) {
      _showError('Pilih file bukti pembayaran terlebih dahulu');
      return;
    }
    final fileSize = await _selectedFile!.length();
    if (fileSize > 5 * 1024 * 1024) {
      _showError('Ukuran file maksimal 5MB');
      return;
    }

    setState(() => _isUploading = true);

    try {
      final res = await widget.paymentService.uploadPayment(
        billId: widget.billId,
        filePath: _selectedFile!.path,
      );
      if (!mounted) return;
      setState(() => _isUploading = false);

      if (res.success) {
        // Capture references BEFORE pop
        final callback = widget.onSuccess;
        final billId = widget.billId;
        final customerName = widget.customerName;
        final monthYear = widget.monthYear;
        final totalBill = widget.totalBill;

        Navigator.pop(context); // close upload sheet

        // Navigasi ke halaman sukses
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SuccessPaymentScreen(
              data: SuccessPaymentData(
                customerName: customerName,
                monthYear: monthYear,
                transactionId: '#TRX-${billId.toString().padLeft(6, '0')}',
                totalBill: totalBill,
              ),
            ),
          ),
        );

        callback();
      } else {
        _showError(res.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        _showError('Gagal mengunggah: $e');
      }
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fileName = _selectedFile != null ? _selectedFile!.name : null;
    return Container(
      padding: EdgeInsets.only(
        top: 12,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD1D5DB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Upload Bukti Pembayaran',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Lampirkan struk atau screenshot transaksi Anda',
            maxLines: 2,
            style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Upload area
          GestureDetector(
            onTap: _isUploading ? null : _pickFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedFile != null
                      ? const Color(0xFF007DF1)
                      : const Color(0xFFCBD5E1),
                  width: _selectedFile != null ? 2 : 1.5,
                ),
              ),
              child: fileName != null
                  ? Column(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF10B981),
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fileName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF1F2937),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Ketuk untuk ganti file',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEFF6FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.cloud_upload_outlined,
                            color: Color(0xFF007DF1),
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Klik untuk Upload',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'atau tarik dan lepas file di sini',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF9CA3AF),
                size: 16,
              ),
              const SizedBox(width: 6),
              const Text(
                'Format didukung: JPG, PNG, PDF',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.straighten_rounded,
                color: Color(0xFF9CA3AF),
                size: 16,
              ),
              const SizedBox(width: 6),
              const Text(
                'Ukuran maksimal file: 5MB',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Buttons
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: (_selectedFile == null || _isUploading)
                  ? null
                  : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007DF1),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF93C5FD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Kirim Bukti Pembayaran',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
