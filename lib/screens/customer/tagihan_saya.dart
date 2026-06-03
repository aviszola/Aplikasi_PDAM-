// lib/screens/customer/tagihan_saya.dart
import 'package:flutter/material.dart';
import '../../services/bill_service.dart';
import 'widgets/summary_card.dart';
import '../../models/bill_model.dart';
import 'widgets/filter_chips.dart';
import 'widgets/bill_list_item.dart';
import 'widgets/promo_card.dart';
import 'widgets/animated_bottom_nav.dart';

class TagihanSayaScreen extends StatefulWidget {
  const TagihanSayaScreen({super.key});

  @override
  State<TagihanSayaScreen> createState() => _TagihanSayaScreenState();
}

class _TagihanSayaScreenState extends State<TagihanSayaScreen> {
  String _filter = 'Semua';
  bool _isLoading = false;

  // Mock data awal sesuai spesifikasi desain gambar
  List<BillModel> _bills = [
    BillModel(
      id: 1,
      customerId: 1,
      adminId: null,
      month: 1,
      year: 2025,
      measurementNumber: null,
      usageValue: 24,
      price: 125000,
      paid: false,
      serviceId: null,
    ),
    BillModel(
      id: 2,
      customerId: 1,
      adminId: null,
      month: 12,
      year: 2024,
      measurementNumber: null,
      usageValue: 22,
      price: 120500,
      paid: true,
      serviceId: null,
    ),
    BillModel(
      id: 3,
      customerId: 1,
      adminId: null,
      month: 11,
      year: 2024,
      measurementNumber: null,
      usageValue: 20,
      price: 112000,
      paid: true,
      serviceId: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadBills(); // Ambil data dari API saat layar pertama kali dibuka
  }

  Future<void> _loadBills() async {
    setState(() => _isLoading = true);
    try {
      final response = await BillService().getMyBills();
      if (mounted) {
        setState(() {
          _bills = response.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data tagihan')),
        );
      }
    }
  }

  // Logika memfilter list tagihan secara interaktif
  List<BillModel> get _filteredBills {
    if (_filter == 'Belum Bayar') {
      return _bills
          .where((bill) => !bill.paid && !bill.hasPendingPayment)
          .toList();
    } else if (_filter == 'Menunggu Verifikasi') {
      return _bills.where((bill) => bill.hasPendingPayment).toList();
    } else if (_filter == 'Sudah Bayar') {
      return _bills.where((bill) => bill.paid).toList();
    }
    return _bills;
  }

  // Menghitung total tunggakan secara dinamis untuk SummaryCard
  double get _totalUnpaid {
    return _bills
        .where((bill) => !bill.paid && !bill.hasPendingPayment)
        .fold(0.0, (sum, item) => sum + item.price);
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan MediaQuery agar layouting padding adaptif terhadap lebar layar perangkat
    final double screenPadding = MediaQuery.of(context).size.width > 600
        ? 32.0
        : 20.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5, // Disesuaikan tipis seperti di gambar
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF007DF1),
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tagihan Saya',
          style: TextStyle(
            color: Color(
              0xFF0F4C81,
            ), // Warna disesuaikan dengan navy di aset gambar
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            // Agar interaktif, ikon notifikasi bisa dibungkus InkWell/IconButton
            child: IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF007DF1),
                    size: 26,
                  ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                // Aksi ketika notifikasi ditekan
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadBills,
          color: const Color(0xFF007DF1),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // 1. Filter Chips (Horizontal Scrollable bawaan komponen Anda)
                      FilterChips(
                        selected: _filter,
                        onSelected: (value) => setState(() => _filter = value),
                      ),
                      const SizedBox(height: 16),

                      // 2. Summary Card (Menerima parameter total dinamis)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenPadding,
                        ),
                        child: SummaryCard(totalUnpaid: _totalUnpaid),
                      ),
                      const SizedBox(height: 20),

                      // 3. Bill List (Dinamis & Responsif)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenPadding,
                        ),
                        child: _filteredBills.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: Text(
                                    'Tidak ada data tagihan',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _filteredBills.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (ctx, i) =>
                                    BillListItem(bill: _filteredBills[i]),
                              ),
                      ),
                      const SizedBox(height: 20),

                      // 4. Promo Card
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenPadding,
                        ),
                        child: const PromoCard(),
                      ),

                      // Spacing prevent overlap dengan bottom navigation bar yang melayang
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
        ),
      ),
      bottomNavigationBar: const AnimatedBottomNav(currentIndex: 1),
    );
  }
}
