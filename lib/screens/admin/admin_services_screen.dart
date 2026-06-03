// lib/screens/admin/admin_services_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/service_model.dart';
import '../../services/pdam_service.dart';
import '../../widgets/delete_service_dialog.dart';

class AdminServicesScreen extends StatefulWidget {
  final VoidCallback onBackTap;
  const AdminServicesScreen({super.key, required this.onBackTap});

  @override
  State<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends State<AdminServicesScreen>
    with SingleTickerProviderStateMixin {
  final PdamService _pdamService = PdamService();
  List<ServiceModel> _services = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Colour palette
  static const Color _primary = Color(0xFF007DF1);
  static const Color _danger = Color(0xFFEF4444);
  static const Color _success = Color(0xFF10B981);
  static const Color _bg = Color(0xFFF6F8FD);

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  // ─────────────────────────────────────────
  // DATA LAYER
  // ─────────────────────────────────────────

  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await _pdamService.getAllServices();
      if (!mounted) return;
      if (res.success) {
        setState(() {
          _services = res.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _createService({
    required String name,
    required String minUsage,
    required String maxUsage,
    required String price,
  }) async {
    _showLoadingOverlay();
    final res = await _pdamService.createService(
      name: name,
      minUsage: minUsage,
      maxUsage: maxUsage,
      price: price,
    );
    if (!mounted) return;
    Navigator.of(context).pop(); // close loading
    if (res.success) {
      _showToast('Layanan berhasil ditambahkan', _success);
      _loadServices();
    } else {
      _showToast(res.message, _danger);
    }
  }

  Future<void> _updateService(
    int id, {
    required String name,
    required String minUsage,
    required String maxUsage,
    required String price,
  }) async {
    _showLoadingOverlay();
    final res = await _pdamService.updateService(
      id,
      name: name,
      minUsage: minUsage,
      maxUsage: maxUsage,
      price: price,
    );
    if (!mounted) return;
    Navigator.of(context).pop(); // close loading
    if (res.success) {
      _showToast('Layanan berhasil diperbarui', _success);
      _loadServices();
    } else {
      _showToast(res.message, _danger);
    }
  }

  Future<void> _deleteService(ServiceModel service) async {
    await DeleteServiceDialog.show(
      context: context,
      serviceName: service.name,
      onDelete: () async {
        final res = await _pdamService.deleteService(service.id);
        if (!mounted) return;
        if (res['success'] != true) {
          throw Exception(res['message'] ?? 'Gagal menghapus');
        }
        _loadServices();
      },
    );
  }

  // ─────────────────────────────────────────
  // DIALOGS / SHEETS
  // ─────────────────────────────────────────

  void _showAddSheet() => _showServiceSheet();
  void _showEditSheet(ServiceModel s) => _showServiceSheet(service: s);

  void _showServiceSheet({ServiceModel? service}) {
    final isEdit = service != null;
    final nameCtrl = TextEditingController(text: service?.name ?? '');
    final minCtrl = TextEditingController(text: service?.minUsage ?? '');
    final maxCtrl = TextEditingController(text: service?.maxUsage ?? '');
    final priceCtrl = TextEditingController(text: service?.price ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ─── HEADER ──────────────────────────────────
                    Text(
                      isEdit ? 'Edit Layanan' : 'Tambah Layanan',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Isi detail layanan air PDAM',
                      style: TextStyle(fontSize: 14, color: Color(0xFF757575)),
                    ),
                    const SizedBox(height: 24),

                    // ─── NAMA LAYANAN ────────────────────────────
                    _sheetLabelNew('Nama Layanan'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      autofocus: !isEdit,
                      decoration: _sheetInputNew(
                        hint: 'Contoh: Industri Besar',
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // ─── MIN PENGGUNAAN ──────────────────────────
                    _sheetLabelNew('Min Penggunaan'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: minCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _sheetInputNew(hint: '0 m\u00B3'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        final val = int.tryParse(v);
                        if (val == null || val < 0) return 'Minimal 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // ─── MAX PENGGUNAAN ──────────────────────────
                    _sheetLabelNew('Max Penggunaan'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _sheetInputNew(hint: '100 m\u00B3'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        final maxVal = int.tryParse(v);
                        if (maxVal == null || maxVal < 0) return 'Minimal 0';
                        final minVal = int.tryParse(minCtrl.text);
                        if (minVal != null && maxVal <= minVal) {
                          return 'Harus lebih dari Min Penggunaan';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // ─── HARGA PER M3 ────────────────────────────
                    _sheetLabelNew('Harga per m\u00B3'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _sheetInputNew(hint: '0 IDR'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        final val = int.tryParse(v);
                        if (val == null || val < 0) return 'Minimal 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // ─── TOMBOL ───────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1976D2),
                                side: const BorderSide(
                                  color: Color(0xFFBDBDBD),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              child: const Text('Batal'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                if (!formKey.currentState!.validate()) return;
                                Navigator.of(context).pop();
                                if (isEdit) {
                                  _updateService(
                                    service.id,
                                    name: nameCtrl.text.trim(),
                                    minUsage: minCtrl.text.trim(),
                                    maxUsage: maxCtrl.text.trim(),
                                    price: priceCtrl.text.trim(),
                                  );
                                } else {
                                  _createService(
                                    name: nameCtrl.text.trim(),
                                    minUsage: minCtrl.text.trim(),
                                    maxUsage: maxCtrl.text.trim(),
                                    price: priceCtrl.text.trim(),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1976D2),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              child: const Text('Simpan'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLoadingOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: _primary),
          ),
        ),
      ),
    );
  }

  void _showToast(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─────────────────────────────────────────
  // BUILD — REFACTORED UI
  // ─────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ─── HEADER ─────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFEFF6FF),
                        child: const Icon(
                          Icons.person,
                          color: _primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'PDAM Admin',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _primary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 24),
                    color: const Color(0xFF0F4C81),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // ─── TITLE + BADGE ──────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Flexible(
                    child: Text(
                      'Kelola Layanan',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_services.length} Layanan',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ─── SEARCH BAR ─────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                height: 52,
                child: TextField(
                  onChanged: (v) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari layanan atau ID...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F7FB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _primary, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),

            // ─── BODY ───────────────────────────────────────────
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: _showAddSheet,
          backgroundColor: _primary,
          elevation: 8,
          child: const Icon(Icons.add, size: 36, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildSkeleton();
    if (_errorMessage != null) return _buildError();
    if (_services.isEmpty) return _buildEmpty();
    return _buildList();
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _loadServices,
      color: _primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: _services.length,
        itemBuilder: (_, i) => _ServiceCard(
          service: _services[i],
          onEdit: () => _showEditSheet(_services[i]),
          onDelete: () => _deleteService(_services[i]),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      itemCount: 5,
      itemBuilder: (_, _) => _SkeletonCard(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 60,
            color: Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gagal memuat data layanan',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadServices,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(backgroundColor: _primary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.miscellaneous_services_outlined,
            size: 64,
            color: Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada layanan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Layanan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────

  Widget _sheetLabelNew(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 0),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF424242),
      ),
    ),
  );

  InputDecoration _sheetInputNew({required String hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 14),
    filled: true,
    fillColor: const Color(0xFFF5F7FB),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF1976D2), width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
    ),
  );
}

// ─────────────────────────────────────────
// SERVICE CARD WIDGET — REFACTORED UI
// ─────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onDelete,
  });

  String get _serviceCode => 'SR-${service.id.toString().padLeft(3, '0')}';

  String get _categoryLabel {
    final n = service.name.toLowerCase();
    if (n.contains('industri') || n.contains('niaga')) {
      return 'Sektor Industri';
    } else if (n.contains('sosial') || n.contains('khusus')) {
      return 'Prioritas Khusus';
    } else {
      return 'Prioritas Tinggi';
    }
  }

  String get _updateDate {
    final raw = service.updatedAt ?? service.createdAt;
    if (raw == null) return '-';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return raw.length >= 10 ? raw.substring(0, 10) : raw;
    }
  }

  String _formatPrice(double amount) {
    final intVal = amount.toInt();
    if (intVal >= 1000) {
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
    return 'Rp $intVal';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── BLUE ACCENT STRIP ────────────────────────
              Container(
                width: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF0066CC),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                  ),
                ),
              ),

              // ─── CARD CONTENT ─────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── HEADER: CODE + ACTIONS ───────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _serviceCode,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF718096),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Edit button
                              GestureDetector(
                                onTap: onEdit,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF5FF),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Color(0xFF007DF1),
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Delete button
                              GestureDetector(
                                onTap: onDelete,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFEF4444),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // ─── SERVICE NAME ─────────────────────
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ─── DIVIDER ─────────────────────────
                      Container(height: 1, color: const Color(0xFFE2E8F0)),
                      const SizedBox(height: 12),

                      // ─── 2-COLUMN INFO ────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Range Pemakaian',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${service.minUsage} - ${service.maxUsage} m³',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A202C),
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
                                  'Harga per m³',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatPrice(service.priceDouble),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0066CC),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ─── FOOTER ─────────────────────────
                      Container(height: 1, color: const Color(0xFFE2E8F0)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 16,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _categoryLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Terakhir diupdate: $_updateDate',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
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
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// SKELETON CARD WIDGET
// ─────────────────────────────────────────

class _SkeletonCard extends StatefulWidget {
  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 0.9).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) {
        return Container(
          height: 120,
          decoration: BoxDecoration(
            color: Color.lerp(
              const Color(0xFFE2E8F0),
              const Color(0xFFF8FAFC),
              _anim.value,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }
}