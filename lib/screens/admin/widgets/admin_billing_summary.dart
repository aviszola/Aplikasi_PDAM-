// lib/screens/admin/widgets/admin_billing_summary.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminBillingSummary extends StatefulWidget {
  const AdminBillingSummary({super.key});

  @override
  State<AdminBillingSummary> createState() => _AdminBillingSummaryState();
}

class _AdminBillingSummaryState extends State<AdminBillingSummary> {
  int _selectedBarIndex = 5; // Default 'Jun' (index 5)

  final List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun'];
  final List<double> _billingValues = [12.4, 22.8, 38.2, 18.5, 30.1, 42.5];
  final List<String> _efficiencies = [
    '+8.2%',
    '+9.5%',
    '+11.1%',
    '+6.4%',
    '+10.2%',
    '+12.4%',
  ];

  @override
  Widget build(BuildContext context) {
    // Validasi range index agar tidak terjadi out of bounds error saat data berubah
    final int safeIndex = _selectedBarIndex.clamp(0, _billingValues.length - 1);
    final activeValue = _billingValues[safeIndex];
    final activeEfficiency = _efficiencies[safeIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF1A202C,
            ).withOpacity(0.03), // Diubah ke versi aman jika SDK berbeda
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Tagihan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Color(0xFF718096),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),

          // FlChart BarChart representation
          RepaintBoundary(
            child: SizedBox(
              height: 140,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 50,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchCallback: (FlTouchEvent event, BarTouchResponse? response) {
                      // PERBAIKAN: Pastikan response & spot tidak null, dan abaikan jika event pointer up / lepas sentuh
                      if (response == null || response.spot == null) return;

                      // Hanya update state jika user benar-benar menekan atau menggeser di atas bar chart
                      if (event is FlTapDownEvent ||
                          event is FlPanUpdateEvent) {
                        setState(() {
                          _selectedBarIndex =
                              response.spot!.touchedBarGroupIndex;
                        });
                      }
                    },
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => const Color(0xFF1A202C),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          'Rp ${rod.toY}M',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < _months.length) {
                            final isSel = idx == _selectedBarIndex;
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                _months[idx],
                                style: TextStyle(
                                  color: isSel
                                      ? const Color(0xFF007DF1)
                                      : const Color(0xFF718096),
                                  fontWeight: isSel
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(_months.length, (index) {
                    final isSel = index == _selectedBarIndex;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: _billingValues[index],
                          color: isSel
                              ? const Color(0xFF00569E)
                              : const Color(0xFF007DF1).withOpacity(0.65),
                          width: 22,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Total Penagihan & Efisiensi Bottom Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Penagihan',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718096),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${activeValue}M',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF007DF1),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Efisiensi',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718096),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeEfficiency,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
