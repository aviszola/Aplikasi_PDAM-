import 'dart:ui';
import 'package:flutter/material.dart';
// Sesuaikan dengan path file LoginScreen di projekmu
import 'package:ukl/screens/loginscreen.dart'; 

/// Menampilkan dialog sukses registrasi sesuai desain modern premium.
Future<void> showSuccessDialogPremium(BuildContext context) async {
  const Color successGreen = Color(0xFF17B26A);
  const Color secondaryText = Color(0xFF64748B);
  const Color decorativeBlue = Color(0xFF60A5FA);

  final media = MediaQuery.of(context);
  final double shortestSide = media.size.shortestSide;
  final double dialogWidth = (shortestSide < 380) ? media.size.width - 48 : media.size.width * 0.78;
  final double dialogPaddingH = (shortestSide < 380) ? 20 : 26;
  final double dialogPaddingV = (shortestSide < 380) ? 28 : 36;
  final double radius = (shortestSide < 380) ? 26 : 30;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Registrasi berhasil',
    barrierColor: Colors.transparent, // Diatur transparan karena blur dihandle di dalam BackdropFilter
    transitionDuration: const Duration(milliseconds: 340),
    
    // 1. PERBAIKAN UTAMA: Konten UI utama dipindahkan ke pageBuilder agar terdaftar di widget tree dengan benar
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final effectiveWidth = dialogWidth.clamp(280.0, maxWidth - 24);

            return Material(
              type: MaterialType.transparency,
              child: Container(
                width: effectiveWidth,
                padding: EdgeInsets.symmetric(
                  horizontal: dialogPaddingH,
                  vertical: dialogPaddingV,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 28,
                      spreadRadius: 0,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ikon sukses centang hijau modern + dekorasi bulatan biru
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: -6,
                          right: -6,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xFF7DD3FC),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -6,
                          left: -2,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: decorativeBlue.withValues(alpha: 0.65),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Container(
                          width: (shortestSide < 380) ? 84 : 92,
                          height: (shortestSide < 380) ? 84 : 92,
                          decoration: BoxDecoration(
                            color: successGreen.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                        Container(
                          width: (shortestSide < 380) ? 60 : 66,
                          height: (shortestSide < 380) ? 60 : 66,
                          decoration: BoxDecoration(
                            color: successGreen,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: successGreen.withValues(alpha: 0.28),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: (shortestSide < 380) ? 30 : 34,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: (shortestSide < 380) ? 18 : 24),

                    // Title
                    Text(
                      'Registrasi Berhasil!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (shortestSide < 380) ? 20 : 22,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: const Color(0xFF0F172A),
                      ),
                    ),

                    SizedBox(height: (shortestSide < 380) ? 10 : 14),

                    // Subtitle
                    Text(
                      'Data Anda telah terdaftar dalam sistem PDAM Smart. Silakan gunakan username dan password untuk masuk ke aplikasi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (shortestSide < 380) ? 13.5 : 14,
                        color: secondaryText,
                        height: 1.55,
                      ),
                    ),

                    SizedBox(height: (shortestSide < 380) ? 22 : 28),

                    // Button kustom full width
                    SizedBox(
                      width: double.infinity,
                      child: _SuccessActionButton(
                        onPressed: () {
                          // Tutup dialog kustom terlebih dahulu
                          Navigator.of(context).pop();
                          
                          // Pindah ke Login Screen dan hapus semua stack page sebelumnya (supaya tidak bisa back ke register lagi)
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        label: 'Masuk Sekarang',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },

    // 2. PERBAIKAN KEDUA: transitionBuilder sekarang murni untuk efek animasi (Fade, Scale, dan Blur Background)
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return Stack(
        children: [
          // Efek blur pada background belakangan dialog
          Positioned.fill(
            child: FadeTransition(
              opacity: curved,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          
          // Animasi Fade & Scale pada kotak dialog (menggunakan 'child' dari pageBuilder)
          FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.93, end: 1.0).animate(curved),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

class _SuccessActionButton extends StatefulWidget {
  const _SuccessActionButton({
    required this.onPressed,
    required this.label,
  });

  final VoidCallback onPressed;
  final String label;

  @override
  State<_SuccessActionButton> createState() => _SuccessActionButtonState();
}

class _SuccessActionButtonState extends State<_SuccessActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const Color navyButton = Color(0xFF0F172A);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      height: 52,
      decoration: BoxDecoration(
        color: navyButton,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!_pressed)
            BoxShadow(
              color: navyButton.withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 0.6,
        ),
      ),
      transform: _pressed
          ? Matrix4.translationValues(0.0, 1.5, 0.0) // Efek sedikit turun saat ditekan
          : Matrix4.identity(),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        splashColor: Colors.white.withValues(alpha: 0.15),
        highlightColor: Colors.white.withValues(alpha: 0.05),
        onTap: widget.onPressed,
        onHighlightChanged: (value) {
          setState(() => _pressed = value);
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.login_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}