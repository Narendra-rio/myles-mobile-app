import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/dummy_auth.dart';
import 'edit_biodata_screen.dart';

class ProfilMuridScreen extends StatelessWidget {
  final RegisteredUser user;
  final int totalJadwal;
  final int totalMateri;
  final int totalTugas;
  final ValueChanged<RegisteredUser>? onUserUpdated;
  final ValueChanged<RegisteredUser>? onUpdateUser;
  final VoidCallback? onLogout;
  final Future<void> Function()? onRefresh;

  const ProfilMuridScreen({
    super.key,
    required this.user,
    this.totalJadwal = 0,
    this.totalMateri = 0,
    this.totalTugas = 0,
    this.onUserUpdated,
    this.onUpdateUser,
    this.onLogout,
    this.onRefresh,
  });

  static const List<Color> avatarPalette = [
    Color(0xFF3F51B5),
    Color(0xFF0F766E),
    Color(0xFFB45309),
    Color(0xFF6D28D9),
    Color(0xFFBE185D),
    Color(0xFF1D4ED8),
  ];

  static const List<String> _namaBulan = [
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

  String _formatTanggal(DateTime date) {
    return '${date.day} ${_namaBulan[date.month - 1]} ${date.year}';
  }

  String get _inisial {
    final parts =
        user.nama.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String get _jenjangSingkat {
    final j = (user.jenjang ?? '').trim();
    return j.isNotEmpty ? j : 'SMA';
  }

  String get _jenjangLengkap {
    switch (_jenjangSingkat.toUpperCase()) {
      case 'SD':
        return 'Sekolah Dasar (SD)';
      case 'SMP':
        return 'Sekolah Menengah Pertama (SMP)';
      case 'SMA':
        return 'Sekolah Menengah Atas (SMA)';
      default:
        return 'Umum';
    }
  }

  Future<void> _openEditBiodata(BuildContext context) async {
    final updatedUser = await Navigator.push<RegisteredUser>(
      context,
      MaterialPageRoute(
        builder: (_) => EditBiodataScreen(user: user),
      ),
    );
    if (updatedUser != null) {
      onUserUpdated?.call(updatedUser);
      onUpdateUser?.call(updatedUser);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Keluar dari Akun?',
            style: TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          content: const Text(
            'Kamu perlu masuk kembali menggunakan email dan kata sandi untuk mengakses akun murid.',
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    if (keluar == true) {
      if (onLogout != null) {
        onLogout!();
      } else if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarColor =
        avatarPalette[user.avatarColorIndex % avatarPalette.length];

    final content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profil Murid',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola informasi pribadi & jenjang belajarmu',
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 18),

          // Kartu Identitas Biru
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowPrimary,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: -24,
                    bottom: -24,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        color: Color(0x16FFFFFF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        color: Color(0x14FFFFFF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: avatarColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accent,
                              width: 3,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _inisial,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.nama,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.school_outlined,
                                size: 14,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Murid • $_jenjangSingkat',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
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

          const SizedBox(height: 14),

          // Ringkasan Statistik Belajar
          Row(
            children: [
              Expanded(child: _buildStatTile('Jadwal', '$totalJadwal')),
              const SizedBox(width: 10),
              Expanded(child: _buildStatTile('Materi', '$totalMateri')),
              const SizedBox(width: 10),
              Expanded(child: _buildStatTile('Tugas', '$totalTugas')),
            ],
          ),

          const SizedBox(height: 16),

          // Kartu Informasi & Biodata
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowSoft,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Informasi & Biodata',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softIndigo,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Profil Terdaftar',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildRow(
                  icon: Icons.school_outlined,
                  label: 'Jenjang Pendidikan',
                  value: _jenjangLengkap,
                ),
                _buildDivider(),
                _buildRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: user.email,
                ),
                _buildDivider(),
                _buildRow(
                  icon: Icons.phone_outlined,
                  label: 'Nomor HP / WhatsApp',
                  value: user.nomorHp.isNotEmpty ? user.nomorHp : '-',
                ),
                _buildDivider(),
                _buildRow(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat',
                  value: user.alamat.isNotEmpty ? user.alamat : '-',
                ),
                _buildDivider(),
                _buildRow(
                  icon: Icons.cake_outlined,
                  label: 'Tanggal Lahir',
                  value: _formatTanggal(user.tanggalLahir),
                ),
                _buildDivider(),
                _buildRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Jenis Kelamin',
                  value: user.jenisKelamin.isNotEmpty ? user.jenisKelamin : '-',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowPrimary,
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: () => _openEditBiodata(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: const Text(
                'Edit Biodata Diri',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error, width: 1.3),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text(
              'Keluar Akun',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      bottom: false,
      child: onRefresh != null
          ? RefreshIndicator(
              color: AppColors.primary,
              onRefresh: onRefresh!,
              child: content,
            )
          : content,
    );
  }

  Widget _buildStatTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowSoft,
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 9),
      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3C4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}