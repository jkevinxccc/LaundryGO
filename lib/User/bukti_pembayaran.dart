import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/supabase_service.dart';
import 'cart_state.dart';
import 'dashboard.dart';

class BuktiPembayaranPage extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final String metodePembayaran;
  final int totalHarga;

  const BuktiPembayaranPage({
    super.key,
    required this.items,
    required this.metodePembayaran,
    required this.totalHarga,
  });

  @override
  State<BuktiPembayaranPage> createState() => _BuktiPembayaranPageState();
}

class _BuktiPembayaranPageState extends State<BuktiPembayaranPage> {
  // ── Palet warna ──────────────────────────────────────────────────────────
  static const Color kBackground = Color(0xFFAFCBE2);
  static const Color kOrange = Color(0xFFDB9558);
  static const Color kCream = Color(0xFFFDF4D2);

  Uint8List? _imageBytes;
  String? _imageExt;
  bool _isUploading = false;

  // ── Pilih foto dari galeri ────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();

    // Dapatkan ekstensi dari picked.name / mimeType (kompatibel Web, Android, iOS)
    String ext = 'jpg';
    if (picked.name.contains('.')) {
      ext = picked.name.split('.').last.toLowerCase();
    } else if (picked.mimeType != null && picked.mimeType!.contains('/')) {
      ext = picked.mimeType!.split('/').last.toLowerCase();
    }
    if (ext == 'jpeg') ext = 'jpg';
    if (!['jpg', 'png', 'webp'].contains(ext)) {
      ext = 'jpg';
    }

    setState(() {
      _imageBytes = bytes;
      _imageExt = ext;
    });
  }

  // ── Konfirmasi: upload ke Storage lalu buat pesanan ───────────────────────
  Future<void> _handleKonfirmasi() async {
    if (_imageBytes == null || _imageExt == null) return;
    if (_isUploading) return;

    setState(() => _isUploading = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: kOrange)),
    );

    try {
      // 1. Buat pesanan dulu — dapat idPesanan
      final idPesanan = await SupabaseService.buatPesanan(
        items: widget.items,
        metodePembayaran: widget.metodePembayaran,
      );

      // 2. Upload bukti pembayaran ke Storage
      await SupabaseService.uploadBuktiPembayaran(
        _imageBytes!,
        _imageExt!,
        idPesanan,
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // tutup loading

      // 3. Clear cart
      LaundryCart.instance.clearCart();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Pembayaran QRIS berhasil! Bukti pembayaran berhasil diunggah.'),
          backgroundColor: Color(0xFF2DBC9E),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // 4. Navigasi ke halaman pesanan
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 1)),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // tutup loading
      setState(() => _isUploading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Gagal mengkonfirmasi: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = _imageBytes != null;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // ── Kartu Unggah Bukti Pembayaran ────────────────────────────
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Judul
                    const Text(
                      'Unggah Bukti Pembayaran',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: kOrange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    // Subtitle
                    const Text(
                      'Silahkan Unggah Bukti Pembayaran Anda setelah melakukan pembayaran qris',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // Area preview / placeholder gambar
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5EBD0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: kOrange.withValues(alpha: 0.5), width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: hasImage
                            ? Image.memory(
                                _imageBytes!,
                                fit: BoxFit.cover,
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(Icons.image_outlined,
                                          size: 56,
                                          color: kOrange.withValues(alpha: 0.6)),
                                      Positioned(
                                        right: -6,
                                        bottom: -4,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: kOrange,
                                            shape: BoxShape.circle,
                                          ),
                                          padding: const EdgeInsets.all(2),
                                          child: const Icon(Icons.add,
                                              size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Ketuk untuk memilih foto',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: kOrange.withValues(alpha: 0.7)),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tombol Pilih Foto
                    SizedBox(
                      width: 130,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: _pickImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kOrange,
                          shape: const StadiumBorder(),
                          elevation: 2,
                        ),
                        child: const Text(
                          'Pilih Foto',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Kartu Peringatan ─────────────────────────────────────────
              _buildCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: kOrange, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Peringatan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: kOrange,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Pastikan foto terlihat jelas nominal informasi tanggal dapat terlihat dengan jelas',
                            style:
                                TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Tombol Konfirmasi ─────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: (hasImage && !_isUploading)
                      ? _handleKonfirmasi
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 3,
                  ),
                  child: Text(
                    'Konfirmasi',
                    style: TextStyle(
                      color: hasImage ? Colors.black87 : Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper: kartu krem dengan border orange ───────────────────────────────
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kOrange.withValues(alpha: 0.5), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
