import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class PelangganPage extends StatefulWidget {
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  static const Color kBg = Color(0xFFAFCBE2);
  static const Color kSage = Color(0xFF97A87A);
  static const Color kOrange = Color(0xFFDB9558);

  late Future<List<Map<String, dynamic>>> _pelangganFuture;

  @override
  void initState() {
    super.initState();
    _loadPelanggan();
  }

  void _loadPelanggan() {
    _pelangganFuture = SupabaseService.getAllPelanggan();
  }

  Future<void> _refresh() async {
    setState(_loadPelanggan);
    await _pelangganFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== Header: Tombol Back + Judul Pelanggan =====
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.black87,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Pelanggan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ===== Daftar Pelanggan dari Supabase =====
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _pelangganFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: kOrange),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Gagal memuat data pelanggan.',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () => setState(_loadPelanggan),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kOrange,
                                foregroundColor: Colors.black87,
                              ),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final pelangganList = snapshot.data ?? [];
                    if (pelangganList.isEmpty) {
                      return RefreshIndicator(
                        color: kOrange,
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'Belum ada data pelanggan.',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: kOrange,
                      onRefresh: _refresh,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        itemCount: pelangganList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _PelangganCard(
                            pelanggan: pelangganList[index],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PelangganCard extends StatelessWidget {
  final Map<String, dynamic> pelanggan;

  const _PelangganCard({required this.pelanggan});

  @override
  Widget build(BuildContext context) {
    final username = pelanggan['username']?.toString() ?? '-';
    final email = pelanggan['email']?.toString() ?? '-';
    final noTelp = pelanggan['no_telp']?.toString() ?? '-';
    final alamat = pelanggan['alamat']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _PelangganPageState.kSage,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_outline_rounded,
            size: 56,
            color: Color(0xFF2B3022),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoText('Username: $username'),
                _infoText('Email: $email'),
                _infoText('No Telp: $noTelp'),
                _infoText('Alamat: $alamat'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
      ),
    );
  }
}
