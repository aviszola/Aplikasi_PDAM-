import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/bill_model.dart';

class ReceiptPdf {
  /// Generate a PDF receipt for a paid bill and share it (save/share file).
  static Future<void> generateAndPrint(BillModel bill) async {
    await Printing.sharePdf(
      bytes: await _buildPdf(bill),
      filename: 'Struk_Pembayaran_${bill.id}.pdf',
    );
  }

  /// Cetak langsung ke printer thermal / Bluetooth (Android & Windows)
  /// NOTE: Untuk Windows, fungsi directPrintPdf di `printing` versi kamu
  /// sedang mismatch signature sehingga build gagal. Untuk Windows kita
  /// fallback ke preview/layout PDF.
  static Future<void> printDirect(BillModel bill) async {
    try {
      // Windows fallback: jangan pakai directPrintPdf dulu agar build sukses.
      // (Kalau nanti signature sudah sesuai, bisa dikembalikan.)
      if (defaultTargetPlatform == TargetPlatform.windows) {
        await previewPdf(bill);
        return;
      }

      // Android/selain Windows: gunakan direct print.
      // Direct printing di printing 5.14.3 masih mismatch di Windows.
      // Jadi untuk sementara nonaktifkan directPrintPdf agar build Windows sukses.
      await previewPdf(bill);

    } catch (e) {
      debugPrint('Error direct print: $e');
      rethrow;
    }
  }



  /// Preview PDF receipt di layar
  static Future<void> previewPdf(BillModel bill) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async {
        return _buildPdf(bill);
      },
    );
  }

  static Future<Uint8List> _buildPdf(
    BillModel bill, {
    PdfPageFormat? pageFormat,
  }) async {
    final fontData = await PdfGoogleFonts.nunitoRegular();
    final fontBoldData = await PdfGoogleFonts.nunitoBold();

    final pdf = pw.Document();

    final monthNames = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final monthYear = '${monthNames[bill.month]} ${bill.year}';
    final customerNumber =
        bill.customer?['customer_number']?.toString() ?? bill.customerId.toString();
    final customerName = bill.customer?['name']?.toString() ?? 'Pelanggan';
    final serviceName = bill.service?.name ?? '-';
    final meterNumber = bill.measurementNumber ?? '-';
    final tariffPerM3 =
        bill.usageValue > 0 ? bill.calculatedPrice / bill.usageValue : 0.0;
    final address = bill.customer?['address']?.toString() ??
        bill.customer?['alamat']?.toString() ??
        '-';

    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    final ts = pw.ThemeData.withFont(base: fontData, bold: fontBoldData);
    final format = pageFormat ?? PdfPageFormat.a5;
    final isA5 = format == PdfPageFormat.a5;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: pw.EdgeInsets.all(isA5 ? 24 : 4),
        theme: ts,
        build: (context) => [
          pw.Center(
            child: pw.Text('PDAM KOTA',
                style: pw.TextStyle(
                    fontSize: isA5 ? 20 : 14,
                    fontWeight: pw.FontWeight.bold,
                    font: fontBoldData)),
          ),
          pw.Center(
            child: pw.Text('Air Bersih Untuk Semua',
                style: pw.TextStyle(
                    fontSize: isA5 ? 10 : 8, color: PdfColors.grey600)),
          ),
          pw.SizedBox(height: isA5 ? 4 : 2),
          pw.Center(
            child: pw.Text('Jl. Raya PDAM No. 123, Kota',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.Center(
            child: pw.Text('Telp: (021) 12345678',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Divider(thickness: isA5 ? 2 : 1),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Center(
            child: pw.Text('STRUK PEMBAYARAN AIR',
                style: pw.TextStyle(
                    fontSize: isA5 ? 14 : 10,
                    fontWeight: pw.FontWeight.bold,
                    font: fontBoldData)),
          ),
          pw.Center(
            child: pw.Text('Tanggal Cetak: $dateStr',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.Center(
            child: pw.Text('Jam: $timeStr',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.SizedBox(height: isA5 ? 12 : 6),
          _infoRow('No. Pelanggan', customerNumber, isA5: isA5),
          _infoRow('Nama', customerName, isA5: isA5),
          _infoRow('Alamat', address, isA5: isA5),
          _infoRow('No. Meter', meterNumber, isA5: isA5),
          _infoRow('Layanan', serviceName, isA5: isA5),
          _infoRow('Periode', monthYear, isA5: isA5),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Divider(thickness: 0.5, color: PdfColors.grey400),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Center(
            child: pw.Text('RINCIAN TAGIHAN',
                style: pw.TextStyle(
                    fontSize: isA5 ? 11 : 8,
                    fontWeight: pw.FontWeight.bold,
                    font: fontBoldData)),
          ),
          _infoRow('Volume Pemakaian', '${bill.usageValue} m³', isA5: isA5),
          _infoRow('Tarif per m³', _formatCurrency(tariffPerM3), isA5: isA5),
          _infoRow('Biaya Air', _formatCurrency(bill.calculatedPrice), isA5: isA5),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Divider(thickness: 0.5, color: PdfColors.grey400),
          pw.SizedBox(height: isA5 ? 4 : 2),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('TOTAL TAGIHAN',
                  style: pw.TextStyle(
                      fontSize: isA5 ? 12 : 9,
                      fontWeight: pw.FontWeight.bold,
                      font: fontBoldData)),
              pw.Text(_formatCurrency(bill.calculatedPrice),
                  style: pw.TextStyle(
                      fontSize: isA5 ? 13 : 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                      font: fontBoldData)),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Status',
                  style: pw.TextStyle(
                      fontSize: isA5 ? 10 : 7, color: PdfColors.grey600)),
              pw.Text(bill.statusLabel,
                  style: pw.TextStyle(
                      fontSize: isA5 ? 10 : 7,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green700,
                      font: fontBoldData)),
            ],
          ),
          if (bill.payments != null && bill.payments!.isNotEmpty)
            ..._buildPaymentInfo(bill, isA5: isA5, boldFont: fontBoldData),
          pw.SizedBox(height: isA5 ? 16 : 8),
          pw.Divider(thickness: 0.5, color: PdfColors.grey400),
          pw.SizedBox(height: isA5 ? 8 : 4),
          pw.Center(
            child: pw.Text('Terima kasih atas pembayaran Anda.',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.Center(
            child: pw.Text('Simpan struk ini sebagai bukti pembayaran.',
                style: pw.TextStyle(
                    fontSize: isA5 ? 9 : 7, color: PdfColors.grey600)),
          ),
          pw.SizedBox(height: isA5 ? 20 : 10),
          pw.Center(
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: 'PDAM-BILL-${bill.id}-$dateStr',
              width: isA5 ? 80 : 50,
              height: isA5 ? 80 : 50,
            ),
          ),
          pw.Center(
            child: pw.Text('ID: ${bill.id}',
                style: pw.TextStyle(
                    fontSize: isA5 ? 8 : 6, color: PdfColors.grey500)),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static List<pw.Widget> _buildPaymentInfo(
    BillModel bill, {
    required bool isA5,
    pw.Font? boldFont,
  }) {
    final payments = bill.payments!;
    final lastPayment = payments.isNotEmpty ? payments.last : null;

    if (lastPayment == null || lastPayment is! Map) return [];

    final paymentDate = lastPayment['payment_date']?.toString() ?? '-';
    final paymentMethod = lastPayment['payment_method']?.toString() ?? 'Transfer';
    final verified = lastPayment['verified'] == true || lastPayment['verified'] == 1;

    return [
      pw.SizedBox(height: isA5 ? 8 : 4),
      pw.Divider(thickness: 0.5, color: PdfColors.grey400),
      pw.SizedBox(height: isA5 ? 8 : 4),
      pw.Center(
        child: pw.Text('INFO PEMBAYARAN',
            style: pw.TextStyle(
                fontSize: isA5 ? 11 : 8,
                fontWeight: pw.FontWeight.bold,
                font: boldFont)),
      ),
      _infoRow('Tanggal Bayar', paymentDate, isA5: isA5),
      _infoRow('Metode', paymentMethod, isA5: isA5),
      _infoRow('Status', verified ? 'Terverifikasi' : 'Menunggu Verifikasi', isA5: isA5),
    ];
  }

  static pw.Widget _infoRow(String label, String value, {bool isA5 = true}) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: isA5 ? 3 : 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  fontSize: isA5 ? 10 : 7, color: PdfColors.grey700)),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: isA5 ? 10 : 7, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static String _formatCurrency(double amount) {
    final intVal = amount.toInt();
    if (intVal == 0) return 'Rp 0';
    final s = intVal.toString();
    String r = '';
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      r = s[i] + r;
      c++;
      if (c == 3 && i > 0) {
        r = '.$r';
        c = 0;
      }
    }
    return 'Rp $r';
  }
}