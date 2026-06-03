// lib/screens/customer/widgets/usage_chart_card.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class UsageChartCard extends StatelessWidget {
  final List<double> usageMetrics;
  final List<String> months;
  final int selectedIndex;
  final Function(int) onMonthSelected;
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;

  const UsageChartCard({
    super.key,
    required this.usageMetrics,
    required this.months,
    required this.selectedIndex,
    required this.onMonthSelected,
    this.isLoading = false,
    this.hasError = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint("BUILD: UsageChartCard");
    if (isLoading) {
      return _buildSkeleton();
    }

    if (hasError) {
      return _buildErrorState();
    }

    if (usageMetrics.isEmpty) {
      return _buildEmptyState();
    }

    final activeUsage = usageMetrics[selectedIndex];
    final activeMonth = months[selectedIndex];

    // Convert to spots
    final List<FlSpot> spots = [];
    for (int i = 0; i < usageMetrics.length; i++) {
      spots.add(FlSpot(i.toDouble(), usageMetrics[i]));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A202C).withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Grafik Pemakaian',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '6 Bulan Terakhir (m³)',
                      style: TextStyle(fontSize: 12, color: Color(0xFF718096)),
                    ),
                  ],
                ),

                // Top-right Month Chip & Value
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Bulan $activeMonth',
                        style: const TextStyle(
                          color: Color(0xFF0284C7),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$activeUsage m³',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Real chart
            SizedBox(
              height: 180,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 8, bottom: 4),
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: _getMaxY(usageMetrics),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: _getGridInterval(usageMetrics),
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: const Color(0xFFE2E8F0),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          getTitlesWidget: (value, meta) {
                            if (value == meta.max) return const SizedBox.shrink();
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= months.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                months[idx],
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: idx == selectedIndex
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: idx == selectedIndex
                                      ? const Color(0xFF0284C7)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => const Color(0xFF1E293B),
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            return LineTooltipItem(
                              '${spot.y.toInt()} m³',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            );
                          }).toList();
                        },
                      ),
                      handleBuiltInTouches: true,
                      touchCallback: (event, response) {
                        if (response?.lineBarSpots != null &&
                            response!.lineBarSpots!.isNotEmpty) {
                          onMonthSelected(response.lineBarSpots!.first.spotIndex);
                        }
                      },
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        color: const Color(0xFF0284C7),
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            final isActive = index == selectedIndex;
                            return FlDotCirclePainter(
                              radius: isActive ? 6 : 3,
                              color: isActive
                                  ? const Color(0xFF0284C7)
                                  : Colors.white,
                              strokeWidth: isActive ? 3 : 2,
                              strokeColor: const Color(0xFF0284C7),
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF0284C7).withValues(alpha: 0.25),
                              const Color(0xFF0284C7).withValues(alpha: 0.02),
                            ],
                          ),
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

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 140,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF2F7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 90,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF2F7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.show_chart_rounded, color: Color(0xFFCBD5E1), size: 40),
            SizedBox(height: 8),
            Text(
              'Data pemakaian tidak tersedia',
              style: TextStyle(color: Color(0xFF718096), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  double _getMaxY(List<double> data) {
    if (data.isEmpty) return 10;
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    if (maxVal <= 0) return 10;
    final magnitude = (maxVal * 1.2);
    if (magnitude <= 10) return 10;
    if (magnitude <= 50) return 50;
    if (magnitude <= 100) return 100;
    if (magnitude <= 500) return 500;
    return (magnitude / 100).ceil() * 100;
  }

  double _getGridInterval(List<double> data) {
    final maxY = _getMaxY(data);
    return maxY / 4;
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 40,
            ),
            const SizedBox(height: 8),
            const Text(
              'Gagal memuat grafik',
              style: TextStyle(color: Color(0xFF718096), fontSize: 13),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    color: Color(0xFF007DF1),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
