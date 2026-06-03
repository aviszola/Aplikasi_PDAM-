// lib/screens/customer/customer_dashboard.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/bill_service.dart';
import '../../services/payment_service.dart';
import '../../models/bill_model.dart';
import '../../models/payment_model.dart';
import '../../services/authServices.dart';
import '../profilescreen.dart' as profile_screen;

// Modular Widgets
import 'detail_tagihan_screen.dart';
import 'widgets/welcome_header.dart';
import 'widgets/payment_history_card.dart';
import 'widgets/bill_status_card.dart';
import 'widgets/usage_chart_card.dart';

import 'widgets/payment_item.dart';
import 'widgets/dashboard_bottom_nav.dart';
import '../../utils/receipt_pdf.dart';

class CustomerDashboard extends StatefulWidget {
  final int initialTab;
  const CustomerDashboard({super.key, this.initialTab = 0});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final BillService _billService = BillService();
  final PaymentService _paymentService = PaymentService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  bool _hasError = false;

  // Bills (from API)
  List<BillModel> _bills = [];
  double _totalUnpaidAmount = 0.0;

  // Payments (from API)
  bool _isLoadingPayments = true;
  List<PaymentModel> _payments = [];

  // Profile
  String _customerName = 'Pelanggan';
  String _pdamNumber = 'No. PDAM-001';

  // Search
  String _searchQuery = '';

  // Chart — derived from real bills
  int _selectedChartIndex = 0;
  List<String> _chartMonths = [];
  List<double> _chartUsageMetrics = [];

  late int _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _loadDashboardData();
  }

  // ─── LOAD DATA ────────────────────────────────────────────────────────────

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    // Profile
    try {
      final profileRes = await _authService.getProfile();
      if (mounted && profileRes.success && profileRes.data != null) {
        setState(() {
          _customerName = profileRes.data!.name;
          _pdamNumber =
              'No. PDAM-${profileRes.data!.id.toString().padLeft(3, '0')}';
        });
      }
    } catch (_) {}

    // Bills
    try {
      final response = await _billService.getMyBills();
      if (mounted) {
        if (response.success) {
          double total = 0.0;
          for (var bill in response.data) {
            if (!bill.paid && !bill.hasPendingPayment)
              total += bill.calculatedPrice;
          }
          // Build chart from last 6 months of bills (sorted by year+month)
          final sorted = [...response.data]
            ..sort((a, b) {
              final aDate = a.year * 100 + a.month;
              final bDate = b.year * 100 + b.month;
              return aDate.compareTo(bDate);
            });
          final last6 = sorted.length > 6
              ? sorted.sublist(sorted.length - 6)
              : sorted;
          final months = last6.map((b) => b.monthName.substring(0, 3)).toList();
          final usage = last6.map((b) => b.usageValue.toDouble()).toList();

          setState(() {
            _bills = response.data;
            _totalUnpaidAmount = total;
            _chartMonths = months.isEmpty
                ? ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun']
                : months;
            _chartUsageMetrics = usage.isEmpty ? [0, 0, 0, 0, 0, 0] : usage;
            _selectedChartIndex = _chartMonths.isEmpty
                ? 0
                : _chartMonths.length - 1;
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted)
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
    }

    // Payments
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    if (!mounted) return;
    setState(() => _isLoadingPayments = true);
    try {
      final res = await _paymentService.getMyPayments();
      if (mounted) {
        setState(() {
          _payments = res.success ? res.data : [];
          _isLoadingPayments = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingPayments = false);
    }
  }

  // ─── UTILITIES ────────────────────────────────────────────────────────────

  String _formatCurrency(double amount) {
    String str = amount.toInt().toString();
    if (str.length <= 3) return str;
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      count++;
      if (count == 3 && i > 0) {
        result = '.$result';
        count = 0;
      }
    }
    return result;
  }

  // Get first unpaid bill for payment (skip yg sedang menunggu verifikasi)
  BillModel? get _firstUnpaidBill {
    try {
      return _bills.firstWhere((b) => !b.paid && !b.hasPendingPayment);
    } catch (_) {
      return null;
    }
  }

  // Filtered payments based on search query
  List<PaymentModel> get _filteredPayments {
    if (_searchQuery.isEmpty) return _payments;
    final query = _searchQuery.toLowerCase();
    return _payments.where((p) {
      final billMonth = p.bill?['month'];
      final billYear = p.bill?['year'];
      final months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
      ];
      String monthName = '';
      if (billMonth != null && billMonth is int && billMonth >= 1 && billMonth <= 12) {
        monthName = months[billMonth].toLowerCase();
      }
      final yearStr = billYear?.toString() ?? '';
      final amountStr = p.totalAmount.toInt().toString();
      final statusStr = p.verified ? 'terverifikasi' : 'menunggu';
      final dateStr = (p.paymentDate ?? '').toLowerCase();
      final idStr = 'P${p.id}';

      return monthName.contains(query) ||
          yearStr.contains(query) ||
          amountStr.contains(query) ||
          statusStr.contains(query) ||
          dateStr.contains(query) ||
          idStr.toLowerCase().contains(query) ||
          p.billId.toString().contains(query);
    }).toList();
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      resizeToAvoidBottomInset: false,
      appBar: _currentTab == 3
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 1.0,
              shadowColor: const Color(0xFF1A202C).withValues(alpha: 0.15),
              leading: _currentTab == 0
                  ? null
                  : IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF007DF1),
                      ),
                      onPressed: () => setState(() => _currentTab = 0),
                    ),
              title: Text(
                _currentTab == 0
                    ? 'Water Meter'
                    : _currentTab == 1
                    ? 'Tagihan'
                    : 'Pembayaran',
                style: const TextStyle(
                  color: Color(0xFF007DF1),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              centerTitle: false,
              actions: [
                IconButton(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF1A202C),
                        size: 24,
                      ),
                      if (_totalUnpaidAmount > 0)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  onPressed: _showNotificationDialog,
                ),
                const SizedBox(width: 8),
              ],
            ),
      body: SafeArea(child: _buildCurrentTab(isWide)),
      bottomNavigationBar: DashboardBottomNav(
        currentTab: _currentTab,
        onTabSelected: (index) => setState(() => _currentTab = index),
      ),
    );
  }

  Widget _buildCurrentTab(bool isWide) {
    if (_currentTab == 0) return _buildDashboardView(isWide);
    if (_currentTab == 1) return _buildTagihanView();
    if (_currentTab == 2) return _buildPembayaranView();
    return profile_screen.ProfileScreen(
      onBackTap: () => setState(() => _currentTab = 0),
    );
  }

  // ─── DASHBOARD TAB ────────────────────────────────────────────────────────

  Widget _buildDashboardView(bool isWide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: _loadDashboardData,
          color: const Color(0xFF007DF1),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WelcomeHeader(
                  customerName: _customerName,
                  pdamNumber: _pdamNumber,
                ),
                const SizedBox(height: 20),
                isWide
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                children: [
                                  _buildBillStatusCardComponent(),
                                  const SizedBox(height: 20),
                                  _buildUsageChartComponent(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  _buildRecentPaymentsList(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          _buildBillStatusCardComponent(),
                          const SizedBox(height: 20),
                          _buildUsageChartComponent(),
                          const SizedBox(height: 20),

                          const SizedBox(height: 24),
                          _buildRecentPaymentsList(),
                        ],
                      ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── TAGIHAN TAB ──────────────────────────────────────────────────────────

  Widget _buildTagihanView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Semua Tagihan Saya',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadDashboardData,
              color: const Color(0xFF007DF1),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF007DF1),
                      ),
                    )
                  : _bills.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(
                          child: Text(
                            'Tidak ada riwayat tagihan',
                            style: TextStyle(color: Color(0xFF718096)),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _bills.length,
                      itemBuilder: (context, index) =>
                          _buildBillItemRow(_bills[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillItemRow(BillModel bill) {
    final isPaid = bill.paid;
    final isPending = bill.hasPendingPayment;
    late final Color accentColor, chipBg, chipText;
    if (isPaid) {
      accentColor = const Color(0xFF0D9488);
      chipBg = const Color(0xFFD1FAE5);
      chipText = const Color(0xFF065F46);
    } else if (isPending) {
      accentColor = const Color(0xFFF59E0B);
      chipBg = const Color(0xFFFEF3C7);
      chipText = const Color(0xFFD97706);
    } else {
      accentColor = const Color(0xFFDC2626);
      chipBg = const Color(0xFFFEE2E2);
      chipText = const Color(0xFF991B1B);
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailTagihanScreen(billId: bill.id)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              // Top accent line
              Container(height: 4, color: accentColor),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Row 1: Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${bill.monthName} ${bill.year}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ID Pelanggan: ${bill.customer?['customer_number'] ?? bill.customerId}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            bill.statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: chipText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 12),
                    // Row 2: Details grid
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pemakaian',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${bill.usageValue} m³',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Total Tagihan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${_formatCurrency(bill.calculatedPrice)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF007DF1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 12),
                    // Row 3: Footer
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isPaid
                                ? 'Dibayar pada: 15 Des 2024'
                                : 'Jatuh tempo: 20 Jan 2025',
                            style: TextStyle(
                              fontSize: 12,
                              color: isPaid
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (isPaid) return;
                            _showPaymentUploadSheet(bill);
                          },
                          child: isPaid
                              ? GestureDetector(
                                  onTap: () {
                                    ReceiptPdf.generateAndPrint(bill);
                                  },
                                  child: const Row(
                                    children: [
                                      Text(
                                        'Cetak Struk',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.print_rounded,
                                        color: Color(0xFF4B5563),
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                )
                              : Text(
                                  isPending
                                      ? 'Upload Ulang >'
                                      : 'Bayar Sekarang >',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF007DF1),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── PEMBAYARAN TAB ───────────────────────────────────────────────────────

  Widget _buildPembayaranView() {
    final verifiedCount = _payments.where((p) => p.verified).length;
    final pendingCount = _payments.where((p) => !p.verified).length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ringkasan section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Tahun 2024',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF007DF1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Summary cards row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD1FAE5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF10B981),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Terverifikasi',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          Text(
                            verifiedCount.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEF3C7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.more_horiz_rounded,
                          color: Color(0xFFF59E0B),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Menunggu',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          Text(
                            pendingCount.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF59E0B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Daftar Transaksi header
          const Text(
            'Daftar Transaksi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          // Search bar
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Cari transaksi...',
              hintStyle: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFF94A3B8),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF007DF1), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // List
          Expanded(
            child: _isLoadingPayments
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF007DF1)),
                  )
                : _payments.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          color: Color(0xFFCBD5E1),
                          size: 48,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada riwayat pembayaran',
                          style: TextStyle(color: Color(0xFF718096)),
                        ),
                      ],
                    ),
                  )
                 : RefreshIndicator(
                    onRefresh: _loadPayments,
                    color: const Color(0xFF007DF1),
                    child: _filteredPayments.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 40),
                              Center(
                                child: Text(
                                  'Tidak ada transaksi yang cocok',
                                  style: TextStyle(color: Color(0xFF718096)),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: _filteredPayments.length,
                            itemBuilder: (context, index) => PaymentHistoryCard(
                              payment: _filteredPayments[index],
                              index: index,
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentRow(PaymentModel p, int index) {
    final billMonth = p.bill?['month'];
    final billYear = p.bill?['year'];
    final months = [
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
    String title = 'Pembayaran #${p.id}';
    if (billMonth != null && billYear != null) {
      final mIdx = (billMonth as int) - 1;
      final monthName = (mIdx >= 0 && mIdx < 12) ? months[mIdx] : 'Bulan';
      title = 'Tagihan $monthName $billYear';
    }

    final statusLabel = p.verified ? 'Terverifikasi' : 'Menunggu Verifikasi';
    final date = p.paymentDate ?? '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PaymentItem(
        title: title,
        date: date,
        amount: 'Rp ${_formatCurrency(p.totalAmount)}',
        status: statusLabel,
        heroTag: 'payment_${p.id}_$index',
        onDismissed: null, // real payments should not be swipe-deleted
      ),
    );
  }

  // ─── WIDGET ADAPTERS ──────────────────────────────────────────────────────

  Widget _buildBillStatusCardComponent() {
    return BillStatusCard(
      unpaidAmount: _totalUnpaidAmount,
      onPayTap: _showPaymentOptionsSheet,
    );
  }

  Widget _buildUsageChartComponent() {
    return UsageChartCard(
      usageMetrics: _chartUsageMetrics,
      months: _chartMonths,
      selectedIndex: _selectedChartIndex,
      isLoading: _isLoading,
      hasError: _hasError,
      onRetry: _loadDashboardData,
      onMonthSelected: (index) {
        setState(() => _selectedChartIndex = index);
      },
    );
  }

  Widget _buildRecentPaymentsList() {
    // Show last 3 payments from API
    final recent = _payments.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pembayaran Terakhir',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentTab = 2),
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
          _isLoadingPayments
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF007DF1),
                      ),
                    ),
                  ),
                )
              : recent.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Tidak ada data transaksi.',
                      style: TextStyle(color: Color(0xFF718096), fontSize: 13),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  itemBuilder: (context, index) {
                    final p = recent[index];
                    return _buildPaymentRow(p, index);
                  },
                ),
        ],
      ),
    );
  }

  // ─── PAYMENT UPLOAD FLOW ──────────────────────────────────────────────────

  void _showPaymentOptionsSheet() {
    // If there's an unpaid bill, open the upload sheet for it directly
    final unpaidBill = _firstUnpaidBill;
    if (unpaidBill == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada tagihan yang perlu dibayar'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _showPaymentUploadSheet(unpaidBill);
  }

  void _showPaymentUploadSheet(BillModel bill) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PaymentUploadSheet(
        bill: bill,
        paymentService: _paymentService,
        formatCurrency: _formatCurrency,
        onSuccess: () {
          _loadDashboardData();
          _showSuccessDialog(
            'Pembayaran Diunggah',
            'Bukti pembayaran berhasil dikirim. Menunggu verifikasi admin.',
          );
        },
      ),
    );
  }

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.notifications_rounded, color: Color(0xFF007DF1)),
            SizedBox(width: 10),
            Text('Notifikasi Pelanggan'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_totalUnpaidAmount > 0)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD97706),
                    size: 18,
                  ),
                ),
                title: const Text(
                  'Tagihan Belum Dibayar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  'Total tunggakan Anda: Rp ${_formatCurrency(_totalUnpaidAmount)}',
                  style: const TextStyle(fontSize: 11),
                ),
              )
            else
              const ListTile(
                leading: Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                ),
                title: Text(
                  'Semua tagihan lunas',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    const Color successGreen = Color(0xFF17B26A);
    const Color secondaryText = Color(0xFF64748B);

    final media = MediaQuery.of(context);
    final double shortestSide = media.size.shortestSide;
    final double dialogWidth = (shortestSide < 380)
        ? media.size.width - 48
        : media.size.width * 0.78;
    final double dialogPaddingH = (shortestSide < 380) ? 20 : 26;
    final double dialogPaddingV = (shortestSide < 380) ? 28 : 36;
    final double radius = (shortestSide < 380) ? 26 : 30;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: title,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 340),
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
                                color: const Color(
                                  0xFF60A5FA,
                                ).withValues(alpha: 0.65),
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
                              border: Border.all(color: Colors.white, width: 2),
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
                            child: const Center(
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: (shortestSide < 380) ? 18 : 24),
                      Text(
                        title,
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
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: (shortestSide < 380) ? 13.5 : 14,
                          color: secondaryText,
                          height: 1.55,
                        ),
                      ),
                      SizedBox(height: (shortestSide < 380) ? 22 : 28),
                      SizedBox(
                        width: double.infinity,
                        child: _SuccessDialogButton(
                          onPressed: () => Navigator.pop(context),
                          label: 'OK',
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
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: curved,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(color: Colors.black.withValues(alpha: 0.35)),
                ),
              ),
            ),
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
}

// ─────────────────────────────────────────────────────────────────────────────
// PAYMENT UPLOAD SHEET — image_picker + POST /payments
// ─────────────────────────────────────────────────────────────────────────────

class _PaymentUploadSheet extends StatefulWidget {
  final BillModel bill;
  final PaymentService paymentService;
  final String Function(double) formatCurrency;
  final VoidCallback onSuccess;

  const _PaymentUploadSheet({
    required this.bill,
    required this.paymentService,
    required this.formatCurrency,
    required this.onSuccess,
  });

  @override
  State<_PaymentUploadSheet> createState() => _PaymentUploadSheetState();
}

class _PaymentUploadSheetState extends State<_PaymentUploadSheet> {
  XFile? _pickedFile;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (file != null && mounted) {
        setState(() => _pickedFile = file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memilih gambar: $e')));
      }
    }
  }

  Future<void> _upload() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih bukti pembayaran terlebih dahulu'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final res = await widget.paymentService.uploadPayment(
        billId: widget.bill.id,
        filePath: _pickedFile!.path,
      );

      if (!mounted) return;
      setState(() => _isUploading = false);

      if (res.success) {
        Navigator.pop(context); // close sheet
        widget.onSuccess();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.message),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunggah: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          const Text(
            'Unggah Bukti Pembayaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Tagihan: ${widget.bill.monthName} ${widget.bill.year}  •  Rp ${widget.formatCurrency(widget.bill.calculatedPrice)}',
            style: const TextStyle(color: Color(0xFF718096), fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Image preview / pick area
          GestureDetector(
            onTap: _isUploading ? null : () => _showPickerOptions(),
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _pickedFile != null
                      ? const Color(0xFF007DF1)
                      : const Color(0xFFCBD5E1),
                  width: _pickedFile != null ? 2 : 1,
                ),
              ),
              child: _pickedFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        _pickedFile!.path,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, _) => const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.image_rounded,
                                color: Color(0xFF007DF1),
                                size: 40,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Gambar dipilih',
                                style: TextStyle(
                                  color: Color(0xFF007DF1),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          color: Color(0xFF007DF1),
                          size: 40,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Ketuk untuk pilih bukti transfer',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Kamera atau Galeri',
                          style: TextStyle(
                            color: Color(0xFF718096),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Upload button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isUploading ? null : _upload,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007DF1),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(
                  0xFF007DF1,
                ).withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Kirim Bukti Pembayaran',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: Color(0xFF007DF1),
              ),
              title: const Text(
                'Ambil Foto',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: Color(0xFF007DF1),
              ),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUCCESS DIALOG BUTTON — premium navy style with press animation
// ─────────────────────────────────────────────────────────────────────────────
class _SuccessDialogButton extends StatefulWidget {
  const _SuccessDialogButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  State<_SuccessDialogButton> createState() => _SuccessDialogButtonState();
}

class _SuccessDialogButtonState extends State<_SuccessDialogButton> {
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
          ? Matrix4.translationValues(0.0, 1.5, 0.0)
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
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
