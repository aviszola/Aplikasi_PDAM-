import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/custumerService.dart';
import '../services/bill_service.dart';
import '../services/pdam_service.dart';

class CreateBillSheet extends StatefulWidget {
  final VoidCallback onSuccess;

  const CreateBillSheet({super.key, required this.onSuccess});

  static void show(BuildContext context, {required VoidCallback onSuccess}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBillSheet(onSuccess: onSuccess),
    );
  }

  @override
  State<CreateBillSheet> createState() => _CreateBillSheetState();
}

class _CreateBillSheetState extends State<CreateBillSheet> {
  final CustomerService _customerService = CustomerService();
  final BillService _billService = BillService();
  final PdamService _pdamService = PdamService();
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _meterCtrl = TextEditingController();
  final TextEditingController _usageCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  List<dynamic> _allCustomers = [];
  List<dynamic> _filteredCustomers = [];
  List<Map<String, dynamic>> _allServices = [];
  bool _showDropdown = false;
  bool _isLoadingCustomers = true;
  dynamic _selectedCustomer;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  double _pricePerM3 = 0.0;

  static const Color _primary = Color(0xFF007DF1);
  static const List<String> _monthNames = [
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

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _searchCtrl.addListener(_onSearchChanged);
    _usageCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _usageCtrl.removeListener(() => setState(() {}));
    _searchCtrl.dispose();
    _meterCtrl.dispose();
    _usageCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filteredCustomers = _allCustomers.where((c) {
        final name = (c['name'] ?? '').toString().toLowerCase();
        final num = (c['customer_number'] ?? '').toString().toLowerCase();
        return name.contains(q) || num.contains(q);
      }).toList();
      _showDropdown =
          _searchCtrl.text.isNotEmpty && _filteredCustomers.isNotEmpty;
    });
    debugPrint(
      '🔍 _onSearchChanged: query="$q" filtered=${_filteredCustomers.length} showDropdown=$_showDropdown',
    );
  }

  Future<void> _loadCustomers() async {
    debugPrint('🔍 _loadCustomers: START');
    try {
      debugPrint('🔍 Calling _customerService.getAllCustomers()...');
      final custRes = await _customerService.getAllCustomers();
      debugPrint(
        '🔍 getAllCustomers() response: success=${custRes['success']}, count=${custRes['count']}',
      );
      debugPrint('🔍 Calling _pdamService.getAllServices()...');
      final servRes = await _pdamService.getAllServices();
      debugPrint(
        '🔍 getAllServices() response: ${servRes.data.length} services',
      );

      if (mounted) {
        final customers = custRes['data'];
        final List<dynamic> customersList;
        if (customers is List) {
          customersList = customers;
          debugPrint('🔍 Customers: ${customersList.length} items');
          for (int i = 0; i < customersList.length && i < 3; i++) {
            final c = customersList[i];
            debugPrint(
              '🔍   Customer[$i]: id=${c['id']} name=${c['name']} service_id=${c['service_id']} (type=${c['service_id']?.runtimeType})',
            );
          }
        } else {
          debugPrint('❌ Customers data NOT List: ${customers?.runtimeType}');
          customersList = [];
        }
        final servicesList = servRes.data.map((s) {
          debugPrint(
            '🔍   Service: id=${s.id} (${s.id.runtimeType}) name=${s.name} price=${s.price} (${s.price.runtimeType})',
          );
          return {'id': s.id, 'name': s.name, 'price': s.price};
        }).toList();

        setState(() {
          _allCustomers = customersList;
          _filteredCustomers = customersList;
          _allServices = servicesList;
          _isLoadingCustomers = false;
        });
        debugPrint(
          '🔍 _loadCustomers DONE: ${customersList.length} customers, ${servicesList.length} services',
        );
      }
    } catch (e) {
      debugPrint('❌❌ _loadCustomers error: $e');
      if (mounted) setState(() => _isLoadingCustomers = false);
    }
  }

  void _selectCustomer(dynamic customer) {
    debugPrint(
      '🔴🔴🔴 _selectCustomer CALLED! name=${customer['name']} service_id=${customer['service_id']}',
    );
    final rawServiceId = customer['service_id'];
    double price = 0.0;
    int parsedServiceId = -1;

    if (rawServiceId != null) {
      if (rawServiceId is int) {
        parsedServiceId = rawServiceId;
      } else {
        parsedServiceId = int.tryParse(rawServiceId.toString()) ?? -1;
      }
      debugPrint(
        '� parsedServiceId=$parsedServiceId, _allServices=${_allServices.length}',
      );

      for (final s in _allServices) {
        debugPrint('�   Comparing s.id=${s['id']} vs $parsedServiceId');
        if (s['id'] == parsedServiceId) {
          final rawPrice = s['price'];
          debugPrint('� MATCH! rawPrice=$rawPrice');
          if (rawPrice is double) {
            price = rawPrice;
          } else if (rawPrice is int) {
            price = rawPrice.toDouble();
          } else {
            price = double.tryParse(rawPrice?.toString() ?? '0') ?? 0.0;
          }
          debugPrint('� price=$price');
          break;
        }
      }
    }
    debugPrint('🔴 FINAL price=$price');

    final generatedMeter =
        '${customer['customer_number']?.toString() ?? 'MTR'}${customer['service_id'] ?? ''}';
    setState(() {
      _selectedCustomer = customer;
      _searchCtrl.text = customer['name']?.toString() ?? '';
      _meterCtrl.text = generatedMeter;
      _showDropdown = false;
      _pricePerM3 = price;
    });
    debugPrint('� _pricePerM3 set to: $price');
    debugPrint('🔴 _selectedCustomer set: ${customer['name']}');
  }

  double get _estimatedTotal {
    final usage = int.tryParse(_usageCtrl.text) ?? 0;
    final result = usage * _pricePerM3;
    debugPrint('💰 _estimatedTotal: $usage x $_pricePerM3 = $result');
    return result;
  }

  String _formatCurrency(double amount) {
    final int v = amount.toInt();
    String str = v.toString();
    if (str.length <= 3) return 'Rp $str';
    String result = '';
    int c = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      c++;
      if (c == 3 && i > 0) {
        result = '.$result';
        c = 0;
      }
    }
    return 'Rp $result';
  }

  Future<void> _submit() async {
    if (_selectedCustomer == null) {
      _showSnack('Pilih customer terlebih dahulu', Colors.orange);
      return;
    }
    if (_usageCtrl.text.isEmpty) {
      _showSnack('Isi nilai pemakaian', Colors.orange);
      return;
    }
    final usage = int.tryParse(_usageCtrl.text);
    if (usage == null || usage <= 0) {
      _showSnack('Nilai pemakaian harus angka lebih dari 0', Colors.orange);
      return;
    }

    // Simpan data yang diperlukan SEBELUM sheet ditutup
    final customerId = _selectedCustomer!['id'] as int;
    final meterNumber = _meterCtrl.text.trim().isNotEmpty
        ? _meterCtrl.text.trim()
        : '${_selectedYear}${_selectedMonth.toString().padLeft(2, '0')}${_selectedCustomer['id']}';
    final billingMonth = _selectedMonth;
    final billingYear = _selectedYear;
    final billUsage = usage;
    final priceOk = _pricePerM3 > 0;

    debugPrint('📤 Create Bill START');
    debugPrint('📤 customerId=$customerId');
    debugPrint('📤 serviceId=${_selectedCustomer['service_id']}');
    debugPrint('📤 meter=$meterNumber');
    debugPrint('📤 usage=$billUsage');
    debugPrint('📤 pricePerM3=$_pricePerM3');

    if (!priceOk) {
      _showSnack(
        'Customer ini belum memiliki layanan/service aktif',
        const Color(0xFFEF4444),
      );
      return;
    }

    // Pre-check: cek apakah tagihan untuk customer + bulan + tahun sudah ada
    final alreadyExists = await _billService.isBillExists(
      customerId,
      billingMonth,
      billingYear,
    );
    if (alreadyExists) {
      _showSnack(
        'Tagihan untuk customer ini pada ${_monthNames[billingMonth - 1]} $billingYear sudah ada',
        const Color(0xFFEF4444),
      );
      return;
    }

    // Simpan ScaffoldMessenger SEBELUM pop agar snackbar tetap bisa muncul
    final messenger = ScaffoldMessenger.of(context);
    final successCallback = widget.onSuccess;

    Navigator.of(context).pop(); // close sheet

    try {
      debugPrint('📤 Calling _billService.createBill()...');
      final res = await _billService.createBill(
        customerId: customerId,
        month: billingMonth,
        year: billingYear,
        measurementNumber: meterNumber,
        usageValue: billUsage,
        price: _estimatedTotal, // kirim price sesuai perhitungan admin
      );

      debugPrint(
        '📥 createBill response: success=${res.success}, message=${res.message}',
      );
      debugPrint('📥 Response data: ${res.data != null ? 'not null' : 'null'}');

      if (res.success) {
        successCallback();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Tagihan berhasil dibuat'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              res.message.isNotEmpty ? res.message : 'Gagal membuat tagihan',
            ),
            backgroundColor: Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ createBill EXCEPTION: $e');
      debugPrint('❌ Stack: ${StackTrace.current}');
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Gagal: ${e.toString().length > 100 ? e.toString().substring(0, 100) : e}',
          ),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD1D5DB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buat Tagihan Baru',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Masukkan data penggunaan air',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF6B7280),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _sectionLabel('Pilih Customer'),
                  const SizedBox(height: 8),
                  _buildCustomerSearch(),
                  const SizedBox(height: 24),
                  _sectionLabel('Pilih Bulan & Tahun'),
                  const SizedBox(height: 8),
                  _buildMonthYearSelector(),
                  const SizedBox(height: 24),
                  _sectionLabel('Data Pemakaian Air'),
                  const SizedBox(height: 8),
                  _buildUsageFields(),
                  const SizedBox(height: 24),
                  _buildEstimationCard(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007DF1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Buat Tagihan'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Color(0xFF374151),
    ),
  );

  Widget _buildCustomerSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchCtrl,
          focusNode: _searchFocus,
          decoration: InputDecoration(
            hintText: 'Cari nama atau ID pelanggan...',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF9CA3AF),
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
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
              borderSide: const BorderSide(color: _primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 16,
            ),
          ),
        ),

        // FIX: Pakai Offstage agar ListTile selalu ada di widget tree
        // tapi hanya terlihat saat _showDropdown = true
        Offstage(
          offstage: !_showDropdown,
          child: Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: const [
                BoxShadow(color: Color(0x0A000000), blurRadius: 8),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _filteredCustomers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = _filteredCustomers[i];
                final name = c['name']?.toString() ?? '-';
                final num = c['customer_number']?.toString() ?? '-';
                debugPrint('🔵 Rendering ListTile[$i]: name=$name');
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFEFF6FF),
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Color(0xFF007DF1),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    num,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  onTap: () {
                    debugPrint('🔵🔵🔵 ListTile TAPPED! name=$name');
                    _selectCustomer(c);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthYearSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Bulan',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$_selectedYear',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF007DF1),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 12,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final isSelected = _selectedMonth == (i + 1);
              return GestureDetector(
                onTap: () => setState(() => _selectedMonth = i + 1),
                child: Container(
                  width: 52,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isSelected ? _primary : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? _primary : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _monthNames[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUsageFields() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'No. Meter',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _meterCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'Otomatis',
                  hintStyle: const TextStyle(color: Color(0xFFD1D5DB)),
                  filled: true,
                  fillColor: const Color(0xFFF3F4F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nilai Pakai (m³)',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _usageCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: const TextStyle(color: Color(0xFFD1D5DB)),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  suffixText: 'm³',
                  suffixStyle: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                  ),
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
                    borderSide: const BorderSide(color: _primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEstimationCard() {
    final usage = int.tryParse(_usageCtrl.text) ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF007DF1),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimasi Tagihan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF007DF1),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$usage x ${_formatCurrency(_pricePerM3)}/m³',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatCurrency(_estimatedTotal),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF007DF1),
            ),
          ),
        ],
      ),
    );
  }
}
