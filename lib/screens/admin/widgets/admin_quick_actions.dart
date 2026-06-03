// lib/screens/admin/widgets/admin_quick_actions.dart

import 'package:flutter/material.dart';

class AdminQuickActions extends StatelessWidget {
  final Function(String) onActionTap;

  const AdminQuickActions({
    super.key,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aksi Cepat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _QuickActionItem(
                      title: 'Tambah\nCustomer',
                      icon: Icons.person_add_alt_1_rounded,
                      isActive: true,
                      onTap: () => onActionTap('Tambah Customer'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _QuickActionItem(
                      title: 'Buat Tagihan',
                      icon: Icons.assignment_outlined,
                      isActive: false,
                      onTap: () => onActionTap('Buat Tagihan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionItem(
                      title: 'Kelola Layanan',
                      icon: Icons.construction_rounded,
                      isActive: false,
                      onTap: () => onActionTap('Kelola Layanan'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _QuickActionItem(
                      title: 'Verifikasi',
                      icon: Icons.verified_user_outlined,
                      isActive: false,
                      onTap: () => onActionTap('Verifikasi'),
                    ),
                  ),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_QuickActionItem> createState() => _QuickActionItemState();
}

class _QuickActionItemState extends State<_QuickActionItem> {
  double _scale = 1.0;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF007DF1);
    final activeBg = const Color(0xFF0061BD);
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _scale = 0.94),
        onTapUp: (_) {
          setState(() => _scale = 1.0);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _scale = 1.0),
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              color: widget.isActive 
                  ? activeBg 
                  : (_isHovered ? const Color(0xFFF0F7FF) : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: widget.isActive ? null : Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1A202C).withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(16),
                splashColor: widget.isActive ? Colors.white24 : themeColor.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        widget.icon,
                        color: widget.isActive ? Colors.white : themeColor,
                        size: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: widget.isActive ? Colors.white : const Color(0xFF1A202C),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
