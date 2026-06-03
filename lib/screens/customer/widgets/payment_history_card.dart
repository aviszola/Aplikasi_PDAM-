import 'package:flutter/material.dart';
import '../../../models/payment_model.dart';
import '../../../widgets/detail_pembayaran_sheet.dart';

class PaymentHistoryCard extends StatelessWidget {
  final PaymentModel payment;
  final int index;

  const PaymentHistoryCard({
    super.key,
    required this.payment,
    required this.index,
  });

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
    if (m == null || y == null) return 'Pembayaran #${payment.id}';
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
      return 'Diunggah ${dt.day} ${months[dt.month - 1]}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = payment.verified;
    final accentColor = isVerified
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);
    final badgeBg = isVerified
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFFEF3C7);
    final badgeText = isVerified
        ? const Color(0xFF065F46)
        : const Color(0xFF92400E);
    final statusLabel = isVerified ? 'Terverifikasi' : 'Menunggu';

    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => DetailPembayaranSheet(payment: payment),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 5, color: accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getMonthYear(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _getUploadTime(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: badgeText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatCurrency(payment.totalAmount),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF007DF1),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFFD1D5DB),
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
