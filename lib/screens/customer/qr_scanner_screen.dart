import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  final Function(String qrData)? onScanComplete;

  const QrScannerScreen({super.key, this.onScanComplete});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  MobileScannerController? _scannerController;
  final ImagePicker _picker = ImagePicker();
  bool _isTorchOn = false;
  bool _hasScanned = false;

  bool get _supportsCamera =>
      Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    if (_supportsCamera) {
      _scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null || barcode!.rawValue!.isEmpty) return;

    _hasScanned = true;
    _scannerController?.stop();

    final data = barcode.rawValue!;
    debugPrint('✅ QR Scanned: $data');

    widget.onScanComplete?.call(data);
    Navigator.pop(context, data);
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
      );
      if (file == null || !mounted) return;
      Navigator.pop(context, 'FILE:${file.path}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  void _toggleTorch() {
    if (_supportsCamera && _scannerController != null) {
      setState(() => _isTorchOn = !_isTorchOn);
      _scannerController!.toggleTorch();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportsCamera) {
      return _buildUnsupportedFallback();
    }

    final size = MediaQuery.of(context).size;
    final scanSize = 240.0;
    final left = (size.width - scanSize) / 2;
    final top = (size.height - scanSize) / 2 - 60;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Live camera preview
          MobileScanner(controller: _scannerController!, onDetect: _onDetect),

          // Semi-transparent overlay with scan window cutout
          CustomPaint(
            size: Size.infinite,
            painter: _OverlayPainter(
              scanRect: Rect.fromLTWH(left, top, scanSize, scanSize),
            ),
          ),

          // Animated neon blue scan line
          _ScanLine(scanLeft: left, scanTop: top, scanSize: scanSize),

          // Top instructions
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white70,
                  size: 32,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Scan QRIS PDAM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Arahkan kamera ke kode QRIS untuk melakukan pembayaran',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFC0C0C0), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Text(
                  'Atau impor gambar QRIS dari Galeri',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ActionButton(
                      icon: Icons.image_rounded,
                      onTap: _pickFromGallery,
                    ),
                    _ActionButton(
                      icon: _isTorchOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      onTap: _toggleTorch,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Back button
          Positioned(
            top: 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Fallback UI shown on platforms (Windows, Linux, web) that don't support
  /// [MobileScanner] natively.  Users can still pick a QRIS image from gallery.
  Scaffold _buildUnsupportedFallback() {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Scan QRIS',
          style: TextStyle(
            color: Color(0xFF007DF1),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF007DF1)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.qr_code_scanner_rounded,
                size: 96,
                color: Color(0xFFCBD5E1),
              ),
              const SizedBox(height: 24),
              const Text(
                'Kamera tidak tersedia di platform ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Silakan unggah gambar QRIS dari galeri untuk melanjutkan pembayaran.',
                style: TextStyle(color: Color(0xFF718096), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.image_rounded),
                  label: const Text(
                    'Pilih Gambar QRIS dari Galeri',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007DF1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class _ScanLine extends StatefulWidget {
  final double scanLeft;
  final double scanTop;
  final double scanSize;
  const _ScanLine({
    required this.scanLeft,
    required this.scanTop,
    required this.scanSize,
  });

  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.scanSize,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: widget.scanLeft + 8,
          right: widget.scanLeft + 8,
          top: widget.scanTop + _animation.value,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: const Color(0xFF00BFFF),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00BFFF).withValues(alpha: 0.6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final Rect scanRect;
  const _OverlayPainter({required this.scanRect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.55);

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(
          RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
        ),
      ),
      paint,
    );

    final cornerPaint = Paint()
      ..color = const Color(0xFF00BFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    const cl = 20.0;
    final r = scanRect;
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.top + cl)
        ..lineTo(r.left, r.top)
        ..lineTo(r.left + cl, r.top),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.right - cl, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right, r.top + cl),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.bottom - cl)
        ..lineTo(r.left, r.bottom)
        ..lineTo(r.left + cl, r.bottom),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.right - cl, r.bottom)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.right, r.bottom - cl),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
