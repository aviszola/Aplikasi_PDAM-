import 'package:flutter/material.dart';
import '../../../models/bill_model.dart';
import '../../../utils/receipt_pdf.dart';
import '../detail_tagihan_screen.dart';

class BillListItem extends StatelessWidget {
  final BillModel bill;

  const BillListItem({super.key, required this.bill});

  String _formatCurrency(double amount) {
    final int v = amount.toInt();
    String str = v.toString();
    if (str.length <= 3) return 'Rp $str';
    String result = '';
    int c = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      c++;
      if (c == 3 && i > 0) {
        result = '.$result';
        c = 0;
      }
    }
    return 'Rp $result';
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = bill.paid;
    final isPending = bill.hasPendingPayment;
    late final Color accentColor, chipBg, chipText;
    if (isPaid) {
      accentColor = const Color(0xFF0D9488);
      chipBg = const Color(0xFFD1FAE5);
      chipText = const Color(0xFF065F46);
    } else if (isPending) {
      accentColor = const Color(0xFFF59E0B);
      chipBg = const Color(0xFFFEF3C7);
      chipText = const Color(0xFFD97706);
    } else {
      accentColor = const Color(0xFFDC2626);
      chipBg = const Color(0xFFFEE2E2);
      chipText = const Color(0xFF991B1B);
    }

    return GestureDetector(
      onTap: () => _showBillDetailBottomSheet(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              Container(height: 4, color: accentColor),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ROW 1: Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${bill.monthName} ${bill.year}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'ID Pelanggan: 882910293',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            bill.statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: chipText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 12),
                    // ROW 2: Details
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pemakaian',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${bill.usageValue} m³',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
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
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatCurrency(bill.calculatedPrice),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF007DF1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 12),
                    // ROW 3: Footer
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isPaid
                                ? 'Dibayar pada: 15 Des 2024'
                                : 'Jatuh tempo: 20 Jan 2025',
                            style: TextStyle(
                              fontSize: 12,
                              color: isPaid
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                        if (isPaid)
                          GestureDetector(
                            onTap: () {
                              ReceiptPdf.generateAndPrint(bill);
                            },
                            child: Row(
                              children: [
                                const Text(
                                  'Cetak Struk',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.print_rounded,
                                  color: Color(0xFF4B5563),
                                  size: 18,
                                ),
                              ],
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailTagihanScreen(billId: bill.id),
                              ),
                            ),
                            child: Text(
                              isPending ? 'Upload Ulang >' : 'Bayar Sekarang >',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF007DF1),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBillDetailBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Rincian Tagihan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Bulan & Tahun', '${bill.monthName} ${bill.year}'),
            _buildDetailRow('Volume Pemakaian', '${bill.usageValue} m³'),
            _buildDetailRow('Tarif per m³', 'Rp 10.000'),
            _buildDetailRow('No. Meteran', bill.measurementNumber ?? '-'),
            const Divider(height: 24),
            _buildDetailRow(
              'Total Pembayaran',
              _formatCurrency(bill.calculatedPrice),
              valueStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF007DF1),
              ),
            ),
            const SizedBox(height: 24),
            if (!bill.paid)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Silakan lakukan pembayaran melalui menu Dashboard.',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007DF1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Bayar Sekarang',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF718096), fontSize: 14),
          ),
          Text(
            value,
            style:
                valueStyle ??
                const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A202C),
                ),
          ),
        ],
      ),
    );
  }
}
