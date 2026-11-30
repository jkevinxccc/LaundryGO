import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Gantipassword/ganti_password.dart';
import '../Tentang/tentang.dart';
import '../../services/supabase_service.dart';

/// Warna sesuai desain
class AppColors {
  static const background = Color(0xFFB2CDE3);
  static const tile = Color(0xFFFFF4D1);
  static const orange = Color(0xFFDC9560);
  static const navBar = Color(0xFF9CA777);
  static const navActive = Color(0xFFE0914F);
  static const avatar = Color(0xFFD9D9D9);
  static const text = Color(0xFF111111);
}

class ProfilAdminPage extends StatefulWidget {
  const ProfilAdminPage({super.key});

  @override
  State<ProfilAdminPage> createState() => _ProfilAdminPageState();
}

class _ProfilAdminPageState extends State<ProfilAdminPage> {
  final ImagePicker _imagePicker = ImagePicker();
  Uint8List? _profileImage;
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  String get _profileImageKey {
    final userId = SupabaseService.currentUser?.id ?? 'default';
    return 'admin_profile_image_$userId';
  }

  Future<void> _loadProfileImage() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedImage = preferences.getString(_profileImageKey);
      if (encodedImage != null && mounted) {
        setState(() => _profileImage = base64Decode(encodedImage));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat foto profil: $error')),
      );
    }
  }

  Future<void> _pickProfileImage() async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final selectedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (selectedImage == null) return;

      final imageBytes = await selectedImage.readAsBytes();
      if (imageBytes.isEmpty) {
        throw StateError('File foto yang dipilih kosong');
      }

      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _profileImageKey,
        base64Encode(imageBytes),
      );
      if (!saved) {
        throw StateError('Foto profil tidak dapat disimpan di perangkat ini');
      }

      if (!mounted) return;
      setState(() => _profileImage = imageBytes);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto profil: $error')),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const Text(
            'Profil Admin',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 24),

          // Avatar + info
          Row(
            children: [
              Tooltip(
                message: 'Tambah atau ubah foto profil',
                child: InkWell(
                  onTap: _isPickingImage ? null : _pickProfileImage,
                  customBorder: const CircleBorder(),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.avatar,
                        backgroundImage: _profileImage == null
                            ? null
                            : MemoryImage(_profileImage!),
                        child: _profileImage == null
                            ? const Icon(
                                Icons.person_rounded,
                                size: 48,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.orange,
                          child: _isPickingImage
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  size: 16,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    SupabaseService.currentUser?.username ?? 'Admin',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    SupabaseService.currentUser?.email ?? 'admin@laundrygo.com',
                    style: const TextStyle(fontSize: 12, color: AppColors.text),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Menu
          _MenuTile(
            icon: Icons.lock_outline,
            title: 'Ganti Password',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GantiPasswordPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _MenuTile(
            icon: Icons.info_outline,
            title: 'Tentang Aplikasi',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TentangPage()),
              );
            },
          ),
          const SizedBox(height: 14),

          // Tombol keluar
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () async {
                await SupabaseService.logout();
                if (context.mounted) {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.text,
                elevation: 4,
                shadowColor: Colors.black54,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text(
                'Keluar',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tile,
      borderRadius: BorderRadius.circular(6),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.text),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
