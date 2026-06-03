// lib/screens/admin/widgets/admin_stats_row.dart

import 'package:flutter/material.dart';

class AdminStatsRow extends StatelessWidget {
  final String customerCount;
  final String verificationCount;
  final String serviceCount;

  const AdminStatsRow({
    super.key,
    required this.customerCount,
    required this.verificationCount,
    required this.serviceCount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          // Pelanggan
          _buildStatCard(
            title: 'Pelanggan',
            value: customerCount,
            icon: Icons.people_outline_rounded,
            iconColor: const Color(0xFF007DF1),
            bgColor: const Color(0xFFE0F2FE),
          ),
          const SizedBox(width: 16),
          
          // Verifikasi
          _buildStatCard(
            title: 'Verifikasi',
            value: verificationCount,
            icon: Icons.access_time_filled,
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFEF3C7),
          ),
          const SizedBox(width: 16),
          
          // Pengaturan / Layanan
          _buildStatCard(
            title: 'Layanan',
            value: serviceCount,
            icon: Icons.settings_rounded,
            iconColor: const Color(0xFF15803D),
            bgColor: const Color(0xFFDCFCE7),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A202C).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF1A202C),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
