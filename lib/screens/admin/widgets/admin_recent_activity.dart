// lib/screens/admin/widgets/admin_recent_activity.dart

import 'package:flutter/material.dart';

class AdminRecentActivity extends StatelessWidget {
  final VoidCallback onSeeAllTap;

  const AdminRecentActivity({
    super.key,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Aktivitas Terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
              TextButton(
                onPressed: onSeeAllTap,
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    color: Color(0xFF007DF1),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          Column(
            children: [
              _buildActivityItem(
                name: 'Andi Wijaya',
                details: 'Tagihan Juni • Rp 125.000',
                status: 'Lunas',
                statusColor: const Color(0xFF15803D),
                statusBgColor: const Color(0xFFDCFCE7),
                avatarUrl: 'https://randomuser.me/api/portraits/men/32.jpg',
                initial: 'AW',
              ),
              const SizedBox(height: 12),
              _buildActivityItem(
                name: 'Siti Aminah',
                details: 'Tagihan Juni • Rp 88.500',
                status: 'Proses',
                statusColor: const Color(0xFFD97706),
                statusBgColor: const Color(0xFFFEF3C7),
                avatarUrl: 'https://randomuser.me/api/portraits/women/44.jpg',
                initial: 'SA',
              ),
              const SizedBox(height: 12),
              _buildActivityItem(
                name: 'Rahmat Hidayat',
                details: 'Tagihan Mei • Rp 210.000',
                status: 'Terlambat',
                statusColor: const Color(0xFFB91C1C),
                statusBgColor: const Color(0xFFFEE2E2),
                avatarUrl: 'https://randomuser.me/api/portraits/men/85.jpg',
                initial: 'RH',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required String name,
    required String details,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
    required String avatarUrl,
    required String initial,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A202C).withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFEDF2F7),
            backgroundImage: NetworkImage(avatarUrl),
            child: Text(
              initial,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
