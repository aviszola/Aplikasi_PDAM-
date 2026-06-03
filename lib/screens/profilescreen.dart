import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ==========================================
// 1. MODEL
// ==========================================
import '../services/authServices.dart';
import '../../models/profileResponse.dart';

// ==========================================
// 3. MAIN PROFILE SCREEN
// ==========================================
class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBackTap;
  const ProfileScreen({super.key, this.onBackTap});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late Future<ProfileResponse> _profileFuture;
  final ImagePicker _picker = ImagePicker();

  File? _localPhoto;
  bool _loadingPhoto = false;
  bool _avatarPressed = false;

  @override
  void initState() {
    super.initState();
    _refreshProfile();
  }

  void _refreshProfile() {
    setState(() {
      _profileFuture = _authService.getProfile();
    });
  }

  // ---------- AVATAR BOTTOM SHEET ----------
  void _showAvatarOptions() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AvatarBottomSheet(
        onLihat: () {
          Navigator.pop(ctx);
          _showFullPhoto();
        },
        onGanti: () {
          Navigator.pop(ctx);
          _showPickerSource();
        },
        onHapus: () {
          Navigator.pop(ctx);
          setState(() => _localPhoto = null);
        },
      ),
    );
  }

  void _showFullPhoto() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: _localPhoto != null
                ? Image.file(_localPhoto!, fit: BoxFit.contain)
                : Image.network(
                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=600',
                    fit: BoxFit.contain,
                  ),
          ),
        ),
      ),
    );
  }

  void _showPickerSource() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SourceBottomSheet(
        onKamera: () {
          Navigator.pop(ctx);
          _pickImage(ImageSource.camera);
        },
        onGaleri: () {
          Navigator.pop(ctx);
          _pickImage(ImageSource.gallery);
        },
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() => _loadingPhoto = true);
      final XFile? xfile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (xfile != null && mounted) {
        setState(() {
          _localPhoto = File(xfile.path);
          _loadingPhoto = false;
        });
      } else {
        if (mounted) setState(() => _loadingPhoto = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingPhoto = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ---------- LOGOUT DIALOG ----------
  void _showLogoutDialog() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Konfirmasi Keluar',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar?',
          style: TextStyle(color: Color(0xFF4A5568), fontSize: 14),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFCBD5E0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF4A5568)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handleLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53E3E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      // Navigate ke route awal dan hapus semua stack
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  // ---------- BUILD ----------
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;
    final double contentPadding = isTablet ? 40.0 : 20.0;
    final double maxContentWidth = isTablet ? 650.0 : double.infinity;
    final double avatarRadius = isTablet ? 64.0 : 54.0;
    final double nameFontSize = isTablet ? 26.0 : 22.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Tooltip(
          message: 'Kembali',
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF007DF1),
              size: 24,
            ),
            onPressed: () {
              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
        ),
        title: const Text(
          'Profil',
          style: TextStyle(
            color: Color(0xFF0F4C81),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        actions: [
          Tooltip(
            message: 'Notifikasi',
            child: IconButton(
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFF007DF1),
                size: 24,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Belum ada notifikasi baru')),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<ProfileResponse>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF007DF1)),
            );
          }

          if (snapshot.hasError ||
              snapshot.data == null ||
              !snapshot.data!.success) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      snapshot.data?.message ?? 'Terjadi kesalahan sistem.',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshProfile,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data!.data!;

          return RefreshIndicator(
            onRefresh: () async {
              _refreshProfile();
              await _profileFuture;
            },
            color: const Color(0xFF007DF1),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  padding: EdgeInsets.symmetric(horizontal: contentPadding),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // --- AVATAR HEADER ---
                      RepaintBoundary(
                        child: Center(
                          child: Stack(
                            children: [
                              GestureDetector(
                                onTapDown: (_) =>
                                    setState(() => _avatarPressed = true),
                                onTapUp: (_) {
                                  setState(() => _avatarPressed = false);
                                  _showAvatarOptions();
                                },
                                onTapCancel: () =>
                                    setState(() => _avatarPressed = false),
                                child: Semantics(
                                  label: 'Foto profil, ketuk untuk mengubah',
                                  button: true,
                                  child: AnimatedScale(
                                    scale: _avatarPressed ? 0.93 : 1.0,
                                    duration: const Duration(milliseconds: 120),
                                    curve: Curves.easeOut,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.08),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: _loadingPhoto
                                          ? CircleAvatar(
                                              radius: avatarRadius,
                                              backgroundColor: Colors.grey[200],
                                              child:
                                                  const CircularProgressIndicator(
                                                    color: Color(0xFF007DF1),
                                                    strokeWidth: 2,
                                                  ),
                                            )
                                          : AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 400,
                                              ),
                                              child: CircleAvatar(
                                                key: ValueKey(
                                                  _localPhoto?.path,
                                                ),
                                                radius: avatarRadius,
                                                backgroundColor:
                                                    Colors.grey[300],
                                                backgroundImage:
                                                    _localPhoto != null
                                                    ? FileImage(_localPhoto!)
                                                          as ImageProvider
                                                    : const NetworkImage(
                                                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
                                                      ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),

                              // Edit badge
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Tooltip(
                                  message: 'Ganti foto profil',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _showAvatarOptions,
                                      borderRadius: BorderRadius.circular(100),
                                      child: Ink(
                                        height: 34,
                                        width: 34,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.15),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: Color(0xFF007DF1),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- USER IDENTITY ---
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Edit profil')),
                        ),
                        child: Text(
                          profile.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF007DF1),
                            fontWeight: FontWeight.bold,
                            fontSize: nameFontSize,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Detail akun')),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDF2F7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                (profile.user?.role ?? 'CUSTOMER')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF4A5568),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'ID: ${profile.customerNumber ?? profile.user?.username ?? '-'}',
                              style: const TextStyle(
                                color: Color(0xFF8A99AD),
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // --- DATA PELANGGAN ---
                      _buildProfileCard(
                        title: 'Data Pelanggan',
                        showAction: true,
                        actionText: 'Lihat Detail',
                        onActionTap: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Membuka detail pelanggan...'),
                              ),
                            ),
                        children: [
                          _buildProfileItem(
                            icon: Icons.location_on_outlined,
                            iconColor: const Color(0xFF007DF1),
                            iconBgColor: const Color(0xFFE6F2FF),
                            label: 'Alamat Terdaftar',
                            value:
                                (profile.user?.role == 'CUSTOMER' &&
                                    profile.address != null &&
                                    profile.address!.isNotEmpty)
                                ? profile.address!
                                : (profile.user?.role == 'ADMIN'
                                      ? 'Alamat Admin (Tidak tersedia)'
                                      : '-'),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Alamat terdaftar'),
                                  ),
                                ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(
                              left: 54.0,
                              top: 4,
                              bottom: 4,
                            ),
                            child: Divider(height: 1, color: Color(0xFFEDF2F7)),
                          ),
                          _buildProfileItem(
                            icon: Icons.opacity_rounded,
                            iconColor: const Color(0xFF007DF1),
                            iconBgColor: const Color(0xFFE6F2FF),
                            label: 'Tipe Layanan',
                            value:
                                (profile.user?.role == 'CUSTOMER' &&
                                    profile.service != null)
                                ? profile.service!.name
                                : (profile.user?.role == 'ADMIN'
                                      ? 'Akses Administrator'
                                      : '-'),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tipe layanan')),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // --- INFORMASI AKUN ---
                      _buildProfileCard(
                        title: 'Informasi Akun',
                        children: [
                          _buildProfileItem(
                            icon: Icons.mail_outline_rounded,
                            iconColor: const Color(0xFF4A5568),
                            iconBgColor: const Color(0xFFF7FAFC),
                            value: profile.user?.username != null
                                ? '${profile.user!.username}@email.com'
                                : 'Tidak ada email',
                            trailing: const Icon(
                              Icons.verified_user_rounded,
                              color: Color(0xFFCBD5E0),
                              size: 20,
                            ),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Email akun')),
                                ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(
                              left: 54.0,
                              top: 4,
                              bottom: 4,
                            ),
                            child: Divider(height: 1, color: Color(0xFFEDF2F7)),
                          ),
                          _buildProfileItem(
                            icon: Icons.phone_outlined,
                            iconColor: const Color(0xFF4A5568),
                            iconBgColor: const Color(0xFFF7FAFC),
                            value: profile.phone.isNotEmpty
                                ? profile.phone
                                : 'Tidak ada nomor telepon',
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFFA0AEC0),
                            ),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Edit nomor telepon'),
                                  ),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // --- PENGATURAN LABEL ---
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Text(
                            'PENGATURAN',
                            style: TextStyle(
                              color: Color(0xFF718096),
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // --- SETTINGS CARD ---
                      _buildProfileCard(
                        title: '',
                        hideHeader: true,
                        children: [
                          _buildSettingItem(
                            icon: Icons.lock_outline_rounded,
                            title: 'Ubah Password',
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Ubah password'),
                                  ),
                                ),
                          ),
                          const Divider(height: 1, color: Color(0xFFEDF2F7)),
                          _buildSettingItem(
                            icon: Icons.notifications_none_rounded,
                            title: 'Notifikasi',
                            trailingText: 'Aktif',
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Pengaturan notifikasi'),
                                  ),
                                ),
                          ),
                          const Divider(height: 1, color: Color(0xFFEDF2F7)),
                          _buildSettingItem(
                            icon: Icons.analytics_outlined,
                            title: 'Kebijakan Privasi',
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Kebijakan privasi'),
                                  ),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // --- LOGOUT BUTTON ---
                      Semantics(
                        label: 'Tombol keluar dari akun',
                        button: true,
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _showLogoutDialog,
                            style:
                                OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFE53E3E),
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFFE53E3E),
                                ).copyWith(
                                  overlayColor: WidgetStateProperty.all(
                                    const Color(0xFFE53E3E).withValues(alpha: 0.05),
                                  ),
                                ),
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text(
                              'Keluar dari Akun',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- VERSION ---
                      const Text(
                        'Version 2.4.1 (Stable)',
                        style: TextStyle(
                          color: Color(0xFFA0AEC0),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- CARD WRAPPER ---
  Widget _buildProfileCard({
    required String title,
    required List<Widget> children,
    bool showAction = false,
    String actionText = '',
    VoidCallback? onActionTap,
    bool hideHeader = false,
  }) {
    return _TapFeedback(
      onTap: () {}, // enable ripple effect without navigation
      child: RepaintBoundary(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1A202C).withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hideHeader) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 16.0,
                        right: 16.0,
                        top: 16.0,
                        bottom: 8.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Color(0xFF1A202C),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          if (showAction)
                            InkWell(
                              onTap: onActionTap,
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Text(
                                  actionText,
                                  style: const TextStyle(
                                    color: Color(0xFF007DF1),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: 8.0,
                      top: hideHeader ? 8.0 : 0.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: children,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- DATA ITEM ---
  Widget _buildProfileItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    String? label,
    required String value,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: onTap != null
          ? const Color(0xFF007DF1).withValues(alpha: 0.04)
          : Colors.transparent,
      highlightColor: onTap != null
          ? const Color(0xFF007DF1).withValues(alpha: 0.02)
          : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          crossAxisAlignment: label != null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (label != null) ...[
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF1A202C),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  // --- SETTING ITEM ---
  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      splashColor: const Color(0xFF007DF1).withValues(alpha: 0.05),
      highlightColor: const Color(0xFF007DF1).withValues(alpha: 0.02),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF8FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF007DF1), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1A202C),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: const TextStyle(
                  color: Color(0xFF718096),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFA0AEC0),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. AVATAR BOTTOM SHEET
// ==========================================
// Added tap feedback widget
class _TapFeedback extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _TapFeedback({this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: const Color(0xFF007DF1).withValues(alpha: 0.08),
      highlightColor: const Color(0xFF007DF1).withValues(alpha: 0.04),
      child: child,
    );
  }
}

class _AvatarBottomSheet extends StatelessWidget {
  final VoidCallback onLihat;
  final VoidCallback onGanti;
  final VoidCallback onHapus;

  const _AvatarBottomSheet({
    required this.onLihat,
    required this.onGanti,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Foto Profil',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1A202C),
                ),
              ),
            ),
          ),
          const Divider(height: 16),
          _sheetTile(
            context,
            icon: Icons.image_outlined,
            label: 'Lihat Foto',
            onTap: onLihat,
          ),
          _sheetTile(
            context,
            icon: Icons.edit_outlined,
            label: 'Ganti Foto',
            onTap: onGanti,
          ),
          _sheetTile(
            context,
            icon: Icons.delete_outline_rounded,
            label: 'Hapus Foto',
            color: const Color(0xFFE53E3E),
            onTap: onHapus,
          ),
          const Divider(height: 8),
          _sheetTile(
            context,
            icon: Icons.close_rounded,
            label: 'Batal',
            onTap: () => Navigator.pop(context),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  Widget _sheetTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = const Color(0xFF1A202C),
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 5. SOURCE PICKER BOTTOM SHEET
// ==========================================
class _SourceBottomSheet extends StatelessWidget {
  final VoidCallback onKamera;
  final VoidCallback onGaleri;

  const _SourceBottomSheet({required this.onKamera, required this.onGaleri});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pilih Sumber Foto',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1A202C),
                ),
              ),
            ),
          ),
          const Divider(height: 16),
          InkWell(
            onTap: onKamera,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF007DF1),
                    size: 22,
                  ),
                  SizedBox(width: 16),
                  Text(
                    'Kamera',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: onGaleri,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    color: Color(0xFF007DF1),
                    size: 22,
                  ),
                  SizedBox(width: 16),
                  Text(
                    'Galeri',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}
