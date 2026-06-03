// lib/screens/admin/admin_dashboard.dart

import 'package:flutter/material.dart';
import '../../services/dashboard_service.dart';
import '../../services/authServices.dart';
import '../../services/custumerService.dart';
import '../../services/payment_service.dart';
import '../../services/bill_service.dart';
import '../../models/payment_model.dart';
import '../../models/bill_model.dart';
import '../profilescreen.dart';
import '../registercustumerscreen.dart';
import 'admin_services_screen.dart';
import 'admin_customer_detail.dart';
import 'admin_bill_detail.dart';
import '../../widgets/create_bill_sheet.dart';

// Modular Widgets
import 'widgets/admin_welcome_header.dart';
import 'widgets/admin_stats_row.dart';
import 'widgets/admin_quick_actions.dart';
import 'widgets/admin_billing_summary.dart';
import 'widgets/admin_recent_activity.dart';
import 'widgets/admin_bottom_nav.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final DashboardService _dashboardService = DashboardService();
  final AuthService _authService = AuthService();
  final CustomerService _customerService = CustomerService();
  final PaymentService _paymentService = PaymentService();
  final BillService _billService = BillService();

  bool _isLoading = true;
  int _customerCount = 0;
  int _unverifiedPaymentCount = 0;
  int _serviceCount = 0;
  String _adminName = 'Administrator';

  // Tab state index
  int _currentTab =
      0; // 0: Dashboard, 1: Layanan, 2: Customer, 3: Tagihan, 4: Profil

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dashboardService.getAdminDashboardData();
      if (mounted) {
        setState(() {
          _customerCount = data['customer_count'] ?? 0;
          _unverifiedPaymentCount = data['unverified_payment_count'] ?? 0;
          _serviceCount = data['service_count'] ?? 0;
        });
      }
    } catch (_) {}

    try {
      final profile = await _authService.getProfile();
      if (mounted && profile.success && profile.data != null) {
        setState(() {
          _adminName = profile.data!.name;
        });
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onQuickActionTap(String action) {
    if (action == 'Tambah Customer') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const RegisterCustomerScreen(fromAdmin: true),
        ),
      ).then((_) => _loadDashboardData());
    } else if (action == 'Buat Tagihan') {
      _showCreateBillSheet();
    } else if (action == 'Kelola Layanan') {
      setState(() => _currentTab = 1);
    } else if (action == 'Verifikasi') {
      _showVerifyPaymentsSheet();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      resizeToAvoidBottomInset: false,
      body: SafeArea(top: false, child: _buildCurrentTabContent(isWide)),
      bottomNavigationBar: AdminBottomNav(
        currentTab: _currentTab,
        onTabSelected: (index) {
          setState(() {
            _currentTab = index;
          });
        },
      ),
    );
  }

  Widget _buildCurrentTabContent(bool isWide) {
    if (_currentTab == 0) {
      return _buildDashboardTab(isWide);
    } else if (_currentTab == 1) {
      return AdminServicesScreen(
        onBackTap: () => setState(() => _currentTab = 0),
      );
    } else if (_currentTab == 2) {
      return _buildCustomersTab();
    } else if (_currentTab == 3) {
      return _buildBillsTab();
    } else {
      return ProfileScreen(onBackTap: () => setState(() => _currentTab = 0));
    }
  }

  Widget _buildDashboardTab(bool isWide) {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      color: const Color(0xFF007DF1),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminWelcomeHeader(
              adminName: _adminName,
              onNotificationTap: _showNotificationDialog,
              notificationCount: _unverifiedPaymentCount,
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AdminStatsRow(
                customerCount: _isLoading ? '...' : _customerCount.toString(),
                verificationCount: _isLoading
                    ? '...'
                    : _unverifiedPaymentCount.toString(),
                serviceCount: _isLoading ? '...' : _serviceCount.toString(),
              ),
            ),
            const SizedBox(height: 24),
            AdminQuickActions(onActionTap: _onQuickActionTap),
            const SizedBox(height: 24),

            // ─── GRAFIK PEMAKAIAN ──────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Grafik Pemakaian',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const AdminBillingSummary(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (isWide)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: AdminRecentActivity(
                        onSeeAllTap: _showAllActivitiesSheet,
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AdminRecentActivity(
                  onSeeAllTap: _showAllActivitiesSheet,
                ),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // TAB: CUSTOMERS (Real API)
  // ─────────────────────────────────────────────

  Widget _buildCustomersTab() {
    return _RealCustomersTab(
      customerService: _customerService,
      onBackTap: () => setState(() => _currentTab = 0),
    );
  }

  // Refresh counter untuk notifikasi _RealBillsTab
  int _billRefreshCounter = 0;

  // ─────────────────────────────────────────────
  // TAB: BILLS (Real API)
  // ─────────────────────────────────────────────

  Widget _buildBillsTab() {
    return _RealBillsTab(
      billService: _billService,
      key: ValueKey('bills_tab_$_billRefreshCounter'),
      onBackTap: () => setState(() => _currentTab = 0),
      onRefreshDashboard: _loadDashboardData,
      onCreateBill: _showCreateBillSheet,
    );
  }

  // ─────────────────────────────────────────────
  // BOTTOM SHEETS
  // ─────────────────────────────────────────────

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.notifications_rounded, color: Color(0xFF007DF1)),
            SizedBox(width: 10),
            Text('Notifikasi Admin'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_unverifiedPaymentCount > 0)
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
                  'Pembayaran Menunggu Verifikasi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  '$_unverifiedPaymentCount pembayaran menunggu verifikasi.',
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
                  'Tidak ada notifikasi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  'Semua pembayaran sudah terverifikasi.',
                  style: TextStyle(fontSize: 11),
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

  void _showCreateBillSheet() {
    final wasOnBillsTab = _currentTab == 3;
    CreateBillSheet.show(
      context,
      onSuccess: () {
        debugPrint('📤 Create Bill Success');
        debugPrint('🔄 Triggering onSuccess callback');
        _loadDashboardData();
        // Jika tab bills sedang aktif, force rebuild untuk reload data
        if (wasOnBillsTab) {
          setState(() {
            _billRefreshCounter++;
          });
          debugPrint(
            '🔄 Reloading bills tab (counter=$_billRefreshCounter)...',
          );
        }
      },
    );
  }

  // ─── Verify Payments Sheet (Real API) ──────────────────────────────────────

  void _showVerifyPaymentsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VerifyPaymentsSheet(
        paymentService: _paymentService,
        onVerified: () {
          _loadDashboardData();
        },
      ),
    );
  }

  void _showAllActivitiesSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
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
            const Text(
              'Semua Riwayat Aktivitas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(child: AdminRecentActivity(onSeeAllTap: () {})),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VERIFY PAYMENTS SHEET — Stateful widget (real API)
// ─────────────────────────────────────────────────────────────────────────────

class _VerifyPaymentsSheet extends StatefulWidget {
  final PaymentService paymentService;
  final VoidCallback onVerified;

  const _VerifyPaymentsSheet({
    required this.paymentService,
    required this.onVerified,
  });

  @override
  State<_VerifyPaymentsSheet> createState() => _VerifyPaymentsSheetState();
}

class _VerifyPaymentsSheetState extends State<_VerifyPaymentsSheet> {
  bool _isLoading = true;
  String? _errorMessage;
  List<PaymentModel> _pendingPayments = [];

  @override
  void initState() {
    super.initState();
    _loadPendingPayments();
  }

  Future<void> _loadPendingPayments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await widget.paymentService.getAllPayments();
      if (mounted) {
        if (res.success) {
          setState(() {
            // Only show unverified payments
            _pendingPayments = res.data.where((p) => !p.verified).toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = res.message;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat data: $e';
          _isLoading = false;
        });
      }
    }
  }

  String _formatCurrency(double amount) {
    String str = amount.toInt().toString();
    if (str.length <= 3) return 'Rp $str';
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
    return 'Rp $result';
  }

  String _getCustomerName(PaymentModel p) {
    if (p.bill != null) {
      final customer = p.bill!['customer'];
      if (customer != null && customer['name'] != null) {
        return customer['name'].toString();
      }
    }
    return 'Customer #${p.billId}';
  }

  Future<void> _approve(PaymentModel payment) async {
    final res = await widget.paymentService.verifyAccepted(payment.id);
    if (!mounted) return;
    if (res.success) {
      setState(() {
        _pendingPayments.removeWhere((p) => p.id == payment.id);
      });
      widget.onVerified();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil disetujui'),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _reject(PaymentModel payment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak Pembayaran'),
        content: Text(
          'Apakah Anda yakin ingin menolak pembayaran dari ${_getCustomerName(payment)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final res = await widget.paymentService.verifyRejected(payment.id);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _pendingPayments.removeWhere((p) => p.id == payment.id);
      });
      widget.onVerified();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil ditolak'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menolak'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menunggu Verifikasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (!_isLoading)
                IconButton(
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: Color(0xFF007DF1),
                  ),
                  onPressed: _loadPendingPayments,
                  tooltip: 'Refresh',
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF007DF1)),
                  )
                : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFEF4444),
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF718096)),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadPendingPayments,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                : _pendingPayments.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: Color(0xFF10B981),
                          size: 48,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Tidak ada pembayaran yang menunggu verifikasi',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF718096)),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _pendingPayments.length,
                    separatorBuilder: (context, _) =>
                        const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final p = _pendingPayments[index];
                      final name = _getCustomerName(p);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatCurrency(p.totalAmount),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF007DF1),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (p.paymentDate != null)
                                    Text(
                                      p.paymentDate!,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF718096),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Reject button
                                OutlinedButton(
                                  onPressed: () => _reject(p),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFEF4444),
                                    side: const BorderSide(
                                      color: Color(0xFFEF4444),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Tolak',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Approve button
                                ElevatedButton(
                                  onPressed: () => _approve(p),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Setujui',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CUSTOMERS TAB — Real API — Refactored UI
// ─────────────────────────────────────────────────────────────────────────────

enum CustomerStatus { gold, premium, regular, overdue }

class _RealCustomersTab extends StatefulWidget {
  final CustomerService customerService;
  final VoidCallback onBackTap;

  const _RealCustomersTab({
    required this.customerService,
    required this.onBackTap,
  });

  @override
  State<_RealCustomersTab> createState() => _RealCustomersTabState();
}

class _RealCustomersTabState extends State<_RealCustomersTab> {
  bool _isLoading = true;
  String? _errorMessage;
  List<dynamic> _customers = [];
  List<dynamic> _filtered = [];
  String _filterStatus = 'Semua';
  final TextEditingController _searchCtrl = TextEditingController();

  static const Color _primary = Color(0xFF0B66B2);
  static const Color _primaryDark = Color(0xFF084C85);
  static const Color _bg = Color(0xFFF4F7FB);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _border = Color(0xFFD7E2F0);

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearch);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _customers.where((c) {
        final name = (c['name'] ?? '').toString().toLowerCase();
        final num = (c['customer_number'] ?? '').toString().toLowerCase();
        return name.contains(q) || num.contains(q);
      }).toList();
    });
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await widget.customerService.getAllCustomers();
      if (mounted) {
        if (res['success'] == true) {
          final raw = res['data'];
          final List<dynamic> data;
          if (raw is List) {
            data = raw;
          } else if (raw is Map<String, dynamic>) {
            data = [raw];
          } else {
            data = [];
          }
          setState(() {
            _customers = data;
            _filtered = data;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage =
                res['message']?.toString() ?? 'Gagal memuat data customer';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  List<dynamic> get _filteredByStatus {
    if (_filterStatus == 'Semua') return _filtered;
    return _filtered.where((c) {
      final status = _deriveStatus(c);
      switch (_filterStatus) {
        case 'Aktif':
          return status == CustomerStatus.gold ||
              status == CustomerStatus.premium ||
              status == CustomerStatus.regular;
        case 'Baru':
          return status == CustomerStatus.regular;
        case 'Non Aktif':
          return status == CustomerStatus.overdue;
        default:
          return true;
      }
    }).toList();
  }

  CustomerStatus _deriveStatus(Map c) {
    try {
      if (c['payments'] != null &&
          c['payments'] is List &&
          (c['payments'] as List).isNotEmpty) {
        final hasUnpaid = (c['payments'] as List).any(
          (p) => p is Map && (p['verified'] == false || p['verified'] == 0),
        );
        if (hasUnpaid) return CustomerStatus.overdue;
      }
      if (c['service']?['name']?.toString().toLowerCase().contains('premium') ==
          true)
        return CustomerStatus.premium;
      if (c['service']?['name']?.toString().toLowerCase().contains('gold') ==
          true)
        return CustomerStatus.gold;
      return CustomerStatus.regular;
    } catch (_) {
      return CustomerStatus.regular;
    }
  }

  String _statusLabel(CustomerStatus s) {
    switch (s) {
      case CustomerStatus.gold:
        return 'Gold Member';
      case CustomerStatus.premium:
        return 'Premium';
      case CustomerStatus.regular:
        return 'Regular';
      case CustomerStatus.overdue:
        return 'Menunggak';
    }
  }

  Color _statusColor(CustomerStatus s) {
    switch (s) {
      case CustomerStatus.gold:
        return _primary;
      case CustomerStatus.premium:
        return const Color(0xFF2563EB);
      case CustomerStatus.regular:
        return const Color(0xFF0F766E);
      case CustomerStatus.overdue:
        return const Color(0xFFDC2626);
    }
  }

  Color _avatarBg(CustomerStatus s) {
    switch (s) {
      case CustomerStatus.gold:
        return const Color(0xFFDCEEFF);
      case CustomerStatus.premium:
        return const Color(0xFFE8EEF9);
      case CustomerStatus.regular:
        return const Color(0xFFDDF5F5);
      case CustomerStatus.overdue:
        return const Color(0xFFFFF0F0);
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredByStatus;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ─── CUSTOM HEADER ──────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                        ),
                        child: const CircleAvatar(
                          backgroundColor: Color(0xFFDCEEFF),
                          child: Icon(Icons.person, color: _primary, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'PDAM Admin',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0B5EA8),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 24),
                    color: const Color(0xFF0B5EA8),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // ─── PAGE TITLE + BADGE ────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Text(
                    'Kelola Customer',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${_customers.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ─── SEARCH BAR ────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                height: 52,
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau ID Pelanggan...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF8A94A6),
                      fontSize: 16,
                      decoration: TextDecoration.none,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF8A94A6),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _primary, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── FILTER CHIPS ─────────────────────────────
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: ['Semua', 'Aktif', 'Baru', 'Non Aktif'].map((label) {
                  final isSelected = _filterStatus == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _filterStatus = label),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _primary
                              : const Color(0xFFEAF0F9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: isSelected ? Colors.white : _textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 14,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // ─── BODY ───────────────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _primary),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFEF4444),
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _textSecondary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadCustomers,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : filteredList.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada data customer',
                        style: TextStyle(
                          color: _textSecondary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadCustomers,
                      color: _primary,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filteredList.length,
                        itemBuilder: (_, i) {
                          final c = filteredList[i];
                          final name = c['name']?.toString() ?? 'Unknown';
                          final number =
                              c['customer_number']?.toString() ??
                              'PDAM-${c['id'] ?? ''}';
                          final address = c['address']?.toString() ?? '';
                          final status = _deriveStatus(c);
                          final statusClr = _statusColor(status);
                          final avatarBg = _avatarBg(status);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminCustomerDetailPage(
                                      customer: c as Map<String, dynamic>,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: _border),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: avatarBg,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          _initials(name),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 20,
                                            color: statusClr,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),

                                    // Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: _textPrimary,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                          const SizedBox(height: 0),
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  number,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: _textSecondary,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _statusLabel(status),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: statusClr,
                                                  fontWeight: FontWeight.w500,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (address.isNotEmpty) ...[
                                            const SizedBox(height: 0),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.location_on_outlined,
                                                  size: 14,
                                                  color: _textSecondary,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    address,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Color(0xFF4B5563),
                                                      decoration:
                                                          TextDecoration.none,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),

                                    // Chevron
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 22,
                                      color: Color(0xFF8A94A6),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterCustomerScreen(fromAdmin: true),
              ),
            ).then((_) => _loadCustomers());
          },
          backgroundColor: const Color(0xFF0B66B2),
          elevation: 8,
          child: const Icon(Icons.add, size: 36, color: Colors.white),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BILLS TAB — Real API (Admin view all bills) — Refactored UI
// ─────────────────────────────────────────────────────────────────────────────

class _RealBillsTab extends StatefulWidget {
  final BillService billService;
  final VoidCallback onBackTap;
  final VoidCallback onRefreshDashboard;
  final VoidCallback onCreateBill;

  const _RealBillsTab({
    super.key,
    required this.billService,
    required this.onBackTap,
    required this.onRefreshDashboard,
    required this.onCreateBill,
  });

  @override
  State<_RealBillsTab> createState() => _RealBillsTabState();
}

class _RealBillsTabState extends State<_RealBillsTab> {
  bool _isLoading = true;
  String? _errorMessage;
  List<BillModel> _bills = [];
  String _filter = 'Semua';
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBills();
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBills() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await widget.billService.getAllBills();
      if (mounted) {
        if (res.success) {
          setState(() {
            _bills = res.data;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = res.message;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// Derive bill status from BillModel
  /// Prioritaskan PENDING_VERIFICATION agar tagihan yang sudah dibayar
  /// tapi masih menunggu verifikasi tetap muncul di filter "Perlu Verifikasi".
  String _getBillStatus(BillModel bill) {
    if (bill.payments != null && bill.payments!.isNotEmpty) {
      final hasUnverified = bill.payments!.any((p) {
        if (p is Map) return p['verified'] == false || p['verified'] == 0;
        return false;
      });
      if (hasUnverified) return 'PENDING_VERIFICATION';
    }
    if (bill.paid) return 'PAID';
    return 'UNPAID';
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'PENDING_VERIFICATION':
        return 'Menunggu Verifikasi';
      case 'UNPAID':
        return 'Belum Bayar';
      case 'PAID':
        return 'Lunas';
      default:
        return status;
    }
  }

  Color _getStatusBg(String status) {
    switch (status) {
      case 'PENDING_VERIFICATION':
        return const Color(0xFFFEF3C7);
      case 'UNPAID':
        return const Color(0xFFFEF3C7);
      case 'PAID':
        return const Color(0xFFDCFCE7);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getStatusText(String status) {
    switch (status) {
      case 'PENDING_VERIFICATION':
        return const Color(0xFFD97706);
      case 'UNPAID':
        return const Color(0xFFD97706);
      case 'PAID':
        return const Color(0xFF15803D);
      default:
        return const Color(0xFF718096);
    }
  }

  List<BillModel> get _filteredBills {
    List<BillModel> result = _bills;
    // Apply status filter
    if (_filter == 'Belum Bayar') {
      result = result.where((b) => _getBillStatus(b) == 'UNPAID').toList();
    } else if (_filter == 'Perlu Verifikasi') {
      result = result
          .where((b) => _getBillStatus(b) == 'PENDING_VERIFICATION')
          .toList();
    } else if (_filter == 'Lunas') {
      result = result.where((b) => _getBillStatus(b) == 'PAID').toList();
    }
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((b) {
        final name = (b.customer?['name'] ?? '').toString().toLowerCase();
        final id = b.customerId.toString();
        final custNum = (b.customer?['customer_number'] ?? '')
            .toString()
            .toLowerCase();
        return name.contains(_searchQuery) ||
            id.contains(_searchQuery) ||
            custNum.contains(_searchQuery);
      }).toList();
    }
    return result;
  }

  int get _activeBillCount {
    return _bills.where((b) => !b.paid).length;
  }

  String _formatCurrency(double amount) {
    final int amountInt = amount.toInt();
    String str = amountInt.toString();
    if (str.length <= 3) return 'Rp $str';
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
    return 'Rp $result';
  }

  String _getServiceBadge(BillModel bill) {
    if (bill.service != null) {
      return '${bill.service!.name} / ${bill.service!.minUsageInt}-${bill.service!.maxUsageInt}m³';
    }
    return '-';
  }

  Future<void> _confirmDelete(BillModel bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Tagihan'),
        content: Text(
          'Hapus tagihan ${bill.monthName} ${bill.year}? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final res = await widget.billService.deleteBill(bill.id);
    if (!mounted) return;
    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tagihan berhasil dihapus'),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadBills();
      widget.onRefreshDashboard();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menghapus tagihan'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      body: SafeArea(
        child: Column(
          children: [
            // ─── HEADER ───────────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'PDAM Admin',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F4C81),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF0F4C81),
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // ─── TITLE + BADGE ───────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Text(
                    'Kelola Tagihan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF007DF1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF007DF1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_activeBillCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── FILTER CHIPS ────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      ['Semua', 'Belum Bayar', 'Perlu Verifikasi', 'Lunas'].map(
                        (label) {
                          final isSelected = _filter == label;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: GestureDetector(
                              onTap: () => setState(() => _filter = label),
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF007DF1)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF64748B),
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ).toList(),
                ),
              ),
            ),

            // ─── SEARCH BAR ──────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Cari nama, ID Pelanggan...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF007DF1),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // ─── BODY ────────────────────────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF007DF1),
                      ),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFEF4444),
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF718096)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadBills,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : _filteredBills.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada tagihan',
                        style: TextStyle(color: Color(0xFF718096)),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadBills,
                      color: const Color(0xFF007DF1),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                        itemCount: _filteredBills.length,
                        itemBuilder: (_, i) {
                          final bill = _filteredBills[i];
                          final status = _getBillStatus(bill);
                          final statusLabel = _getStatusLabel(status);
                          final statusBg = _getStatusBg(status);
                          final statusTextColor = _getStatusText(status);
                          final customerName =
                              bill.customer?['name']?.toString() ??
                              'Customer #${bill.customerId}';
                          final customerNumber =
                              bill.customer?['customer_number']?.toString() ??
                              bill.customerId.toString();
                          final serviceBadge = _getServiceBadge(bill);

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminBillDetailPage(
                                    bill: bill,
                                    onVerified: _loadBills,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Tagihan ${bill.monthName} ${bill.year}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF1A202C),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusBg,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          statusLabel,
                                          style: TextStyle(
                                            color: statusTextColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // ─── CUSTOMER ROW ──────────────
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              customerName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Color(0xFF1A202C),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'ID: $customerNumber',
                                              style: const TextStyle(
                                                color: Color(0xFF718096),
                                                fontSize: 12,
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
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          serviceBadge,
                                          style: const TextStyle(
                                            color: Color(0xFF007DF1),
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // ─── USAGE & TOTAL ──────────────
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Penggunaan',
                                              style: TextStyle(
                                                color: Color(0xFF718096),
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${bill.usageValue} m³',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Color(0xFF1A202C),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            const Text(
                                              'Total Tagihan',
                                              style: TextStyle(
                                                color: Color(0xFF718096),
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatCurrency(
                                                bill.calculatedPrice,
                                              ),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Color(0xFF007DF1),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // ─── PENDING VERIFICATION PANEL ──
                                  if (status == 'PENDING_VERIFICATION')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 14),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(
                                              Icons.bolt_rounded,
                                              color: Color(0xFF007DF1),
                                              size: 20,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Bukti pembayaran menunggu verifikasi',
                                              style: TextStyle(
                                                color: Color(0xFF007DF1),
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                  // ─── DELETE BUTTON ─────────────
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: () => _confirmDelete(bill),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Color(0xFFEF4444),
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),

      // ─── FAB ────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => widget.onCreateBill(),
        backgroundColor: const Color(0xFF007DF1),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
