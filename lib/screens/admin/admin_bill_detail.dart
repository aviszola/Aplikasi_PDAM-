import 'package:flutter/material.dart';
import '../../models/bill_model.dart';
import '../../services/payment_service.dart';
import '../../services/api.dart';

class AdminBillDetailPage extends StatefulWidget {
  final BillModel bill;
  final VoidCallback onVerified;

  const AdminBillDetailPage({
    super.key,
    required this.bill,
    required this.onVerified,
  });

  @override
  State<AdminBillDetailPage> createState() => _AdminBillDetailPageState();
}

class _AdminBillDetailPageState extends State<AdminBillDetailPage> {
  final PaymentService _paymentService = PaymentService();
  bool _isVerified = false;
  bool _isRejected = false;

  String _formatCurrency(double amount) {
    final int v = amount.toInt();
    String str = v.toString();
    if (str.length <= 3) return 'Rp $str';
    String r = '';
    int c = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      r = str[i] + r;
      c++;
      if (c == 3 && i > 0) {
        r = '.$r';
        c = 0;
      }
    }
    return 'Rp $r';
  }

  String _getStatusLabel() {
    if (_isVerified) return 'VERIFIED';
    if (_isRejected) return 'REJECTED';
    // Cek status verifikasi dari data payment (lebih akurat dari bill.paid)
    if (widget.bill.payments != null && widget.bill.payments!.isNotEmpty) {
      final firstPayment = widget.bill.payments!.first;
      if (firstPayment is Map) {
        final isVerified =
            firstPayment['verified'] == true || firstPayment['verified'] == 1;
        if (isVerified) return 'VERIFIED';
        return 'UNVERIFIED';
      }
    }
    // Fallback jika tidak ada data payment
    if (widget.bill.paid) return 'VERIFIED';
    return 'UNVERIFIED';
  }

  @override
  Widget build(BuildContext context) {
    final bill = widget.bill;
    final status = _getStatusLabel();
    final pricePerM3 = bill.usageValue > 0
        ? bill.calculatedPrice / bill.usageValue
        : 0.0;
    final adminFee = 15000.0;
    final address = bill.customer?['address']?.toString() ?? '-';
    final customerName =
        bill.customer?['name']?.toString() ?? 'Customer #${bill.customerId}';
    final customerId =
        bill.customer?['customer_number']?.toString() ??
        bill.customerId.toString();
    dynamic paymentProof;
    if (bill.payments != null && bill.payments!.isNotEmpty) {
      final firstPayment = bill.payments!.first;
      if (firstPayment is Map) {
        paymentProof = firstPayment['payment_proof'];
      }
    }
    final monthNames = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Column(
          children: [
            // ─── HEADER ──────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF1F2937),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Detail Tagihan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.edit_rounded,
                      color: Color(0xFF1E88E5),
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // ─── CONTENT ──────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ─── STATUS CARD ──────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _getStatusGradient(status),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: _getStatusGradient(
                              status,
                            ).first.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                status == 'VERIFIED'
                                    ? Icons.check_circle_rounded
                                    : Icons.info_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tagihan ${monthNames[bill.month]} ${bill.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pemakaian Air',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${bill.usageValue} m\u00B3',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'Total Tagihan',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatCurrency(bill.calculatedPrice),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ─── VERIFICATION BANNER ───────────────
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: status == 'UNVERIFIED'
                            ? const Color(0xFFFFF3E0)
                            : status == 'VERIFIED'
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFCE4EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: status == 'UNVERIFIED'
                              ? const Color(0xFFFFCC80)
                              : status == 'VERIFIED'
                              ? const Color(0xFFA5D6A7)
                              : const Color(0xFFEF9A9A),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            status == 'VERIFIED'
                                ? Icons.check_circle_rounded
                                : status == 'REJECTED'
                                ? Icons.cancel_rounded
                                : Icons.bolt_rounded,
                            color: status == 'VERIFIED'
                                ? const Color(0xFF2E7D32)
                                : status == 'REJECTED'
                                ? const Color(0xFFC62828)
                                : const Color(0xFFE65100),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            status == 'VERIFIED'
                                ? 'Pembayaran telah diverifikasi.'
                                : status == 'REJECTED'
                                ? 'Pembayaran ditolak.'
                                : 'Perlu tindakan verifikasi',
                            style: TextStyle(
                              color: status == 'VERIFIED'
                                  ? const Color(0xFF2E7D32)
                                  : status == 'REJECTED'
                                  ? const Color(0xFFC62828)
                                  : const Color(0xFFE65100),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ─── INFORMASI PELANGGAN ──────────────
                    _buildCard(
                      title: 'Informasi Pelanggan',
                      children: [
                        _infoRow('Nama Lengkap', customerName),
                        _infoRow('ID Pelanggan', 'PDAM-${customerId}'),
                        _infoRow('Alamat', address),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ─── RINCIAN PERHITUNGAN ──────────────
                    _buildCard(
                      title: 'Rincian Perhitungan',
                      children: [
                        _calcRow(
                          'Volume Pemakaian',
                          '${bill.usageValue} m\u00B3',
                        ),
                        _calcRow(
                          'Tarif per m\u00B3',
                          _formatCurrency(pricePerM3),
                        ),
                        _calcRow(
                          'Biaya Administrasi',
                          _formatCurrency(adminFee),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Tagihan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              _formatCurrency(bill.calculatedPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Color(0xFF007DF1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ─── BUKTI PEMBAYARAN ──────────────────
                    _buildCard(
                      title: 'Bukti Pembayaran',
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child:
                              paymentProof != null &&
                                  paymentProof.toString().isNotEmpty
                              ? Image.network(
                                  '${ApiConfig.baseUrl}/payment-proof/$paymentProof',
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, _) =>
                                      Container(
                                        height: 200,
                                        color: const Color(0xFFF5F5F5),
                                        child: const Center(
                                          child: Icon(
                                            Icons.image_not_supported_rounded,
                                            size: 40,
                                            color: Color(0xFFBDBDBD),
                                          ),
                                        ),
                                      ),
                                )
                              : Container(
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.receipt_long_rounded,
                                          size: 40,
                                          color: Color(0xFFBDBDBD),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Belum ada bukti pembayaran',
                                          style: TextStyle(
                                            color: Color(0xFF9E9E9E),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            // ─── ACTION BUTTONS / VERIFIED INFO ──────────────────
            if (status == 'UNVERIFIED')
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: () => _rejectPayment(),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text(
                              'Tolak Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFD32F2F),
                              side: const BorderSide(color: Color(0xFFD32F2F)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () => _acceptPayment(),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text(
                              'Terima Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (status == 'VERIFIED' || _isVerified)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF2E7D32),
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Sudah Diverifikasi',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Color> _getStatusGradient(String status) {
    if (status == 'VERIFIED')
      return [const Color(0xFF2E7D32), const Color(0xFF43A047)];
    if (status == 'REJECTED')
      return [const Color(0xFFC62828), const Color(0xFFE53935)];
    return [const Color(0xFF1565C0), const Color(0xFF42A5F5)];
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _calcRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptPayment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin menerima pembayaran ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Ya',
              style: TextStyle(
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      if (widget.bill.payments != null && widget.bill.payments!.isNotEmpty) {
        final paymentId = (widget.bill.payments!.first as Map)['id'];
        final res = await _paymentService.verifyAccepted(paymentId);
        if (mounted && res.success) {
          setState(() => _isVerified = true);
          widget.onVerified();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pembayaran telah diverifikasi.'),
              backgroundColor: Color(0xFF2E7D32),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.message),
              backgroundColor: const Color(0xFFEF4444),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal verifikasi: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _rejectPayment() async {
    final rejectController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan alasan penolakan:'),
            const SizedBox(height: 12),
            TextField(
              controller: rejectController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Alasan penolakan...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Tolak',
              style: TextStyle(
                color: Color(0xFFD32F2F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      if (widget.bill.payments != null && widget.bill.payments!.isNotEmpty) {
        final paymentId = (widget.bill.payments!.first as Map)['id'];
        final res = await _paymentService.verifyRejected(paymentId);
        if (mounted && res['success'] == true) {
          setState(() => _isRejected = true);
          widget.onVerified();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pembayaran ditolak.'),
              backgroundColor: Color(0xFFD32F2F),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menolak: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
