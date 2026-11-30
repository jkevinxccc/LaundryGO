import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

const Color kBg = Color(0xFFAFCBE2);
const Color kOrange = Color(0xFFDB9558);
const Color kCream = Color(0xFFFDF4D2);
const Color kPillActive = Color(0xFF98A676);
const Color kPillInactive = Colors.transparent;

class PendapatanPage extends StatefulWidget {
  final int initialTotalPendapatan;

  const PendapatanPage({
    super.key,
    this.initialTotalPendapatan = 0,
  });

  @override
  State<PendapatanPage> createState() => _PendapatanPageState();
}

class _PendapatanPageState extends State<PendapatanPage> {
  // Mode filter/sort waktu: 'minggu' atau 'bulan'
  String _selectedFilter = 'minggu'; // default sesuai gambar
  bool _isLoading = true;

  int _totalPendapatan = 0;
  int _pendapatanMingguIni = 0;
  int _pendapatanBulanIni = 0;

  @override
  void initState() {
    super.initState();
    _totalPendapatan = widget.initialTotalPendapatan;
    _hitungPendapatan();
  }

  Future<void> _hitungPendapatan() async {
    setState(() => _isLoading = true);
    try {
      // Ambil seluruh data pesanan admin dari Supabase
      final orders = await SupabaseService.getAdminOrders();

      final now = DateTime.now();
      // Awal minggu ini (Senin jam 00:00:00)
      final startOfWeek = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      // Akhir minggu ini (Minggu jam 23:59:59)
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      // Awal bulan ini (Tanggal 1 jam 00:00:00)
      final startOfMonth = DateTime(now.year, now.month, 1);
      // Akhir bulan ini
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

      int totalAcc = 0;
      int mingguAcc = 0;
      int bulanAcc = 0;

      for (final o in orders) {
        final price = (o['price'] as num?)?.toInt() ?? 0;
        totalAcc += price;

        // Ambil tanggal order asli atau parse dari formatted date
        DateTime? orderDate;
        final rawDate = o['raw_date'] ?? o['date'];
        if (rawDate != null) {
          try {
            orderDate = DateTime.tryParse(rawDate.toString())?.toLocal();
          } catch (_) {}
        }

        // Jika parse gagal, coba regex sederhana
        if (orderDate != null) {
          // Cek minggu ini
          if (!orderDate.isBefore(startOfWeek) && orderDate.isBefore(endOfWeek)) {
            mingguAcc += price;
          }
          // Cek bulan ini
          if (!orderDate.isBefore(startOfMonth) && orderDate.isBefore(endOfMonth)) {
            bulanAcc += price;
          }
        } else {
          // Jika pesanan tidak memiliki tanggal valid, masukkan ke periode berjalan
          mingguAcc += price;
          bulanAcc += price;
        }
      }

      if (mounted) {
        setState(() {
          _totalPendapatan = totalAcc > 0 ? totalAcc : widget.initialTotalPendapatan;
          _pendapatanMingguIni = mingguAcc;
          _pendapatanBulanIni = bulanAcc;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatRupiah(int value) {
    final s = value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
    return 'Rp $s';
  }

  @override
  Widget build(BuildContext context) {
    final isMinggu = _selectedFilter == 'minggu';
    final nilaiPeriode = isMinggu ? _pendapatanMingguIni : _pendapatanBulanIni;
    final judulPeriode = isMinggu ? 'Pendapatan Minggu ini' : 'Pendapatan Bulan ini';

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== Header: Tombol Back + Judul Pendapatan =====
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Pendapatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ===== Card Total Pendapatan =====
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: kCream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kOrange, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Pendapatan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatRupiah(_totalPendapatan),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.payments_outlined,
                      size: 40,
                      color: Colors.black87,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ===== Filter / Sort Toggle (Minggu | Bulan) =====
              Center(
                child: Container(
                  width: 220,
                  height: 38,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: kCream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kOrange, width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Tab Minggu
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFilter = 'minggu'),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isMinggu ? kPillActive : kPillInactive,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Minggu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isMinggu ? FontWeight.bold : FontWeight.w500,
                                color: isMinggu ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Tab Bulan
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFilter = 'bulan'),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !isMinggu ? kPillActive : kPillInactive,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Bulan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: !isMinggu ? FontWeight.bold : FontWeight.w500,
                                color: !isMinggu ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ===== Card Hasil Filter Pendapatan (Minggu ini / Bulan ini) =====
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: CircularProgressIndicator(color: kOrange),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: kCream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: kOrange, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Icon Kalender + Dolar Sesuai Desain
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: const Icon(
                              Icons.calendar_month_outlined,
                              size: 34,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Judul Periode dan Nominal Pendapatan
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  judulPeriode,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatRupiah(nilaiPeriode),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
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
}
