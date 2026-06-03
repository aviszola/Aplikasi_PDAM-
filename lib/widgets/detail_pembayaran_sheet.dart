import 'package:flutter/material.dart';
import '../models/payment_model.dart';
import '../services/api.dart';

class DetailPembayaranSheet extends StatelessWidget {
  final PaymentModel payment;

  const DetailPembayaranSheet({super.key, required this.payment});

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

  String _getMonthYear() {
    final m = payment.bill?['month'];
    final y = payment.bill?['year'];
    if (m == null || y == null) return 'Pembayaran';
    const months = [
      '',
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
    final idx = (m is int ? m : int.tryParse(m.toString()) ?? 1) - 1;
    return '${idx >= 0 && idx < 12 ? months[idx] : "Bulan $m"} $y';
  }

  String _getUploadTime() {
    final d = payment.paymentDate;
    if (d == null || d.isEmpty) return '-';
    try {
      final dt = DateTime.parse(d);
      const months = [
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
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return d;
    }
  }

  int _getStepperIndex() {
    if (payment.verified) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final stepperIndex = _getStepperIndex();

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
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
              'Detail Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 20),
            _stepperWidget(stepperIndex),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _infoRow(
                    'Nama Pelanggan',
                    payment.bill?['customer']?['name']?.toString() ??
                        payment.bill?['customer']?.toString() ??
                        'Pelanggan',
                  ),
                  const Divider(height: 16),
                  _infoRow('Periode Tagihan', _getMonthYear()),
                  const Divider(height: 16),
                  _infoRow(
                    'ID Transaksi',
                    '#PAY-${payment.id.toString().padLeft(5, '0')}',
                  ),
                  const Divider(height: 16),
                  _infoRow('Waktu Upload', _getUploadTime()),
                  const Divider(height: 16),
                  _infoRow(
                    'Total Pembayaran',
                    _formatCurrency(payment.totalAmount),
                    isBold: true,
                    isBlue: true,
                  ),
                ],
              ),
            ),
            if (payment.paymentProof != null &&
                payment.paymentProof!.isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    '${ApiConfig.baseUrl}/payment-proof/${payment.paymentProof}',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFF1F5F9),
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_rounded,
                          color: Color(0xFF9CA3AF),
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007DF1),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tutup',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepperWidget(int activeIndex) {
    final steps = ['Dibayar', 'Diverifikasi', 'Selesai'];
    return Row(
      children: List.generate(steps.length, (i) {
        final isActive = i <= activeIndex;
        final isLast = i == steps.length - 1;
        return Expanded(
          child: Row(
            children: [
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i <= activeIndex
                        ? const Color(0xFF10B981)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF10B981)
                          : const Color(0xFFE5E7EB),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isActive
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            )
                          : Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    steps[i],
                    style: TextStyle(
                      fontSize: 10,
                      color: isActive
                          ? const Color(0xFF1F2937)
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
              if (!isLast) const Spacer(),
            ],
          ),
        );
      }),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool isBold = false,
    bool isBlue = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isBlue ? const Color(0xFF007DF1) : const Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    );
  }
}
