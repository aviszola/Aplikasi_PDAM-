// lib/screens/customer/widgets/bill_status_card.dart

import 'package:flutter/material.dart';

class BillStatusCard extends StatefulWidget {
  final double unpaidAmount;
  final VoidCallback onPayTap;

  const BillStatusCard({
    super.key,
    required this.unpaidAmount,
    required this.onPayTap,
  });

  @override
  State<BillStatusCard> createState() => _BillStatusCardState();
}

class _BillStatusCardState extends State<BillStatusCard> {
  double _scale = 1.0;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    debugPrint("BUILD: BillStatusCard");
    final hasUnpaid = widget.unpaidAmount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1.0 - value) * 30),
              child: child,
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: const Border(
              left: BorderSide(color: Color(0xFFF59E0B), width: 6),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A202C).withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left text column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Tagihan',
                      style: TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasUnpaid
                          ? 'Tagihan Belum Dibayar'
                          : 'Semua Tagihan Lunas',
                      style: const TextStyle(
                        color: Color(0xFF1A202C),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rp ${_formatCurrency(widget.unpaidAmount)}',
                      style: const TextStyle(
                        color: Color(0xFF007DF1),
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),

              // Blue Button with press, hover, ripple, and rounded 16
              MouseRegion(
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                child: GestureDetector(
                  onTapDown: (_) => setState(() => _scale = 0.94),
                  onTapUp: (_) {
                    setState(() => _scale = 1.0);
                    widget.onPayTap();
                  },
                  onTapCancel: () => setState(() => _scale = 1.0),
                  child: AnimatedScale(
                    scale: _scale,
                    duration: const Duration(milliseconds: 100),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? const Color(0xFF004B8A)
                            : const Color(0xFF00569E),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF00569E,
                            ).withValues(alpha: 0.3),
                            blurRadius: _isHovered ? 12 : 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    String str = amount.toInt().toString();
    if (str.length <= 3) return str;
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      count++;
      if (count == 3 && i > 0) {
        result = '.$result';
        count = 0;
      }
    }
    return result;
  }
}
