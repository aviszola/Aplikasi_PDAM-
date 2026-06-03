import 'package:flutter/material.dart';
import 'package:ukl/screens/loginscreen.dart';
import 'package:ukl/screens/registeradminscreen.dart';
import 'package:ukl/screens/registercustumerscreen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  // Menyimpan state role mana yang sedang ditekan untuk feedback animasi
  String? _pressedRole;
  // Menyimpan state role mana yang sedang di-hover untuk efek visual
  String? _hoveredRole;

  // Design System Colors
  static const Color _background = Color(0xFFF8FAFC);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _primaryBlue = Color(0xFF007DF1);
  static const Color _softBlueBg = Color(0xFFF0F7FF);
  static const Color _primaryGreen = Color(0xFF10B981);
  static const Color _softGreenBg = Color(0xFFF0FDF4);

  @override
  Widget build(BuildContext context) {
    // Responsive sizing based on screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 600 ? 32.0 : 20.0;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            // 1. CUSTOM APP BAR (Tombol Kembali & Judul Tengah Terpusat)
            _buildAppBar(context, horizontalPadding),

            const Divider(color: _border, height: 1),

            // 2. MAIN SCROLLABLE CONTENT
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: isSmallScreen ? 20.0 : 28.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeaderSection(isSmallScreen),

                    SizedBox(height: isSmallScreen ? 24.0 : 32.0),

                    // Role Cards
                    _buildRoleCard(
                      title: 'ADMIN',
                      description:
                          'Kelola sistem, customer, tagihan, dan layanan PDAM',
                      icon: Icons.shield_outlined,
                      accentColor: _primaryBlue,
                      bgColor: _softBlueBg,
                      role: 'admin',
                      isSmallScreen: isSmallScreen,
                    ),

                    SizedBox(height: isSmallScreen ? 14.0 : 20.0),

                    _buildRoleCard(
                      title: 'CUSTOMER',
                      description:
                          'Pantau penggunaan air dan kelola tagihan Anda',
                      icon: Icons.people_alt_outlined,
                      accentColor: _primaryGreen,
                      bgColor: _softGreenBg,
                      role: 'customer',
                      isSmallScreen: isSmallScreen,
                    ),

                    SizedBox(height: isSmallScreen ? 20.0 : 28.0),

                    // Bottom Info Grid
                    _buildInfoGrid(isSmallScreen),

                    SizedBox(height: isSmallScreen ? 32.0 : 40.0),

                    // Footer Login Link
                    _buildFooterLink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // APP BAR WIDGET
  // ============================================================================
  Widget _buildAppBar(BuildContext context, double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding - 4,
        vertical: 12,
      ),
      child: Row(
        children: [
          // Back Button with precise touch target
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _textPrimary,
                  size: 24,
                ),
              ),
            ),
          ),
          // Centered Title
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 44.0),
              child: Text(
                'Pilih Peran',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                  letterSpacing: 0.15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // HEADER SECTION
  // ============================================================================
  Widget _buildHeaderSection(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar sebagai siapa?',
          style: TextStyle(
            fontSize: isSmallScreen ? 22 : 26,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
            letterSpacing: -0.3,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pilih peran Anda untuk melanjutkan pendaftaran',
          style: TextStyle(
            fontSize: isSmallScreen ? 13 : 14,
            color: _textSecondary,
            height: 1.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // ROLE CARD WIDGET
  // ============================================================================
  Widget _buildRoleCard({
    required String title,
    required String description,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
    required String role,
    required bool isSmallScreen,
  }) {
    final bool isPressed = _pressedRole == role;
    final bool isHovered = _hoveredRole == role;
    final cardHeight = isSmallScreen ? 90.0 : 104.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredRole = role),
      onExit: (_) => setState(() => _hoveredRole = null),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressedRole = role),
        onTapCancel: () => setState(() => _pressedRole = null),
        onTapUp: (_) {
          setState(() => _pressedRole = null);
          _handleRoleSelection(role, title);
        },
        onTap: () {
          setState(() => _pressedRole = null);
          _handleRoleSelection(role, title);
        },
        child: AnimatedScale(
          scale: isPressed ? 0.975 : (isHovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeInOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            height: cardHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: accentColor.withValues(
                  alpha: isPressed ? 0.3 : (isHovered ? 0.2 : 0.0),
                ),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isPressed
                      ? accentColor.withValues(alpha: 0.12)
                      : (isHovered
                            ? accentColor.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.04)),
                  blurRadius: isPressed ? 20 : (isHovered ? 18 : 16),
                  offset: Offset(0, isPressed ? 6 : (isHovered ? 5 : 4)),
                  spreadRadius: isPressed ? 2 : (isHovered ? 1 : 0),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Left Accent Bar
                  Positioned(
                    top: 16,
                    bottom: 16,
                    left: 0,
                    width: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(2),
                          bottomRight: Radius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  // Card Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(22, 18, 18, 18),
                    child: Row(
                      children: [
                        // Icon Container
                        Container(
                          width: isSmallScreen ? 48 : 52,
                          height: isSmallScreen ? 48 : 52,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            size: isSmallScreen ? 24 : 26,
                            color: accentColor,
                          ),
                        ),
                        SizedBox(width: isSmallScreen ? 14 : 16),
                        // Text Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 16 : 17,
                                  fontWeight: FontWeight.w800,
                                  color: accentColor,
                                  letterSpacing: 0.3,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 3 : 4),
                              Text(
                                description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 11.5 : 12.5,
                                  color: _textSecondary,
                                  height: 1.4,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Arrow Icon
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: accentColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleRoleSelection(String role, String title) {
    if (role == 'admin') {
      // Navigate ke halaman registrasi admin
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RegisterAdminScreen()),
      );
    } else if (role == 'customer') {
      // Navigate ke halaman registrasi customer
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RegisterCustomerScreen()),
      );
    }
  }

  // ============================================================================
  // INFO GRID (Bottom Section)
  // ============================================================================
  Widget _buildInfoGrid(bool isSmallScreen) {
    final gridHeight = isSmallScreen ? 80.0 : 95.0;

    return Row(
      children: [
        // Left: Image Box
        Expanded(
          child: Container(
            height: gridHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1518281420975-50db6e5d0a97?q=80&w=300&auto=format&fit=crop',
                ),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withValues(alpha: 0.2), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: isSmallScreen ? 12 : 16),
        // Right: Info Box
        Expanded(
          flex: isSmallScreen ? 1 : 1,
          child: Container(
            height: gridHeight,
            padding: EdgeInsets.all(isSmallScreen ? 12 : 14),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2F6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border, width: 0.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flash_on_rounded,
                  size: isSmallScreen ? 20 : 24,
                  color: _primaryGreen,
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                Text(
                  'Pendaftaran cepat\nhanya butuh 2 menit',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 12,
                    fontWeight: FontWeight.w600,
                    color: _textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // FOOTER LOGIN LINK
  // ============================================================================
  Widget _buildFooterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: TextStyle(
            color: _textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Masuk di sini',
              style: TextStyle(
                color: _primaryBlue,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.15,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
