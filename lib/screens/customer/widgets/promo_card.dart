import 'package:flutter/material.dart';

class PromoCard extends StatelessWidget {
  const PromoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF007DF1), Color(0xFF0056C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Water droplet decorative element
          Positioned(
            right: -10,
            top: -10,
            child: Opacity(
              opacity: 0.15,
              child: Transform.rotate(
                angle: 0.3,
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 80,
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -5,
            child: Opacity(
              opacity: 0.1,
              child: Transform.rotate(
                angle: -0.2,
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hemat air, hemat biaya!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Gunakan fitur pemantau otomatis untuk deteksi kebocoran dini.',
                  maxLines: 2,
                  style: TextStyle(fontSize: 12, color: Color(0xFFD1E4FF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
