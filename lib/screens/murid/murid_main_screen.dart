import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/dummy_auth.dart';
import '../../models/jadwal_model.dart';
import '../../models/materi_model.dart';
import '../../models/tugas_model.dart';
import '../../services/api_service.dart';
import 'beranda_murid_screen.dart';
import 'materi_murid_screen.dart';
import 'profil_murid_screen.dart';
import 'tugas_murid_screen.dart';

class MuridMainScreen extends StatefulWidget {
  final RegisteredUser user;

  const MuridMainScreen({super.key, required this.user});

  @override
  State<MuridMainScreen> createState() => _MuridMainScreenState();
}

class _MuridMainScreenState extends State<MuridMainScreen> {
  late RegisteredUser _currentUser;
  int _selectedIndex = 0;

  bool _isLoading = true;
  String? _errorMessage;

  List<JadwalMuridItem> _jadwalList = [];
  List<MateriItem> _materiList = [];
  List<TugasItem> _tugasList = [];

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadAllData();
  }

  Future<void> _loadAllData({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        ApiService.getSchedules(role: 'murid', userId: _currentUser.id),
        ApiService.getMaterials(role: 'murid', userId: _currentUser.id),
        ApiService.getAssignments(role: 'murid', userId: _currentUser.id),
      ]);

      if (!mounted) return;

      final schedulesRaw = results[0];
      final materialsRaw = results[1];
      final assignmentsRaw = results[2];

      setState(() {
        _jadwalList = schedulesRaw
            .map((e) => JadwalMuridItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _materiList = materialsRaw
            .map((e) => MateriItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _tugasList = assignmentsRaw
            .map((e) => TugasItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  String _formatWaktuKumpul() {
    final now = DateTime.now();
    const bulan = [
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
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${bulan[now.month - 1]}, $jam:$menit WIB';
  }

  Future<void> _handleSubmitTugas({
    required int tugasId,
    required String catatanMurid,
    required String namaFileJawaban,
    String? ukuranJawaban,
  }) async {
    try {
      await ApiService.submitAssignment(tugasId, {
        'catatan_murid': catatanMurid,
        'file_jawaban_name': namaFileJawaban,
        'ukuran_jawaban': ukuranJawaban ?? 'PDF',
        'waktu_dikumpulkan': _formatWaktuKumpul(),
      });
      await _loadAllData(silent: true);
      _showSnack('Tugas berhasil dikumpulkan ke pengajar!');
    } catch (e) {
      _showSnack(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 14),
            Text(
              'Memuat jadwal & materi belajarmu...',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 52,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal Terhubung ke Server',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    switch (_selectedIndex) {
      case 0:
        return BerandaMuridScreen(
          user: _currentUser,
          jadwalList: _jadwalList,
          materiList: _materiList,
          tugasList: _tugasList,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
          onRefresh: () => _loadAllData(silent: true),
        );
      case 1:
        return MateriMuridScreen(
          materiList: _materiList,
          jadwalList: _jadwalList,
          onRefresh: () => _loadAllData(silent: true),
        );
      case 2:
        return TugasMuridScreen(
          tugasList: _tugasList,
          onSubmitTugas: _handleSubmitTugas,
          onRefresh: () => _loadAllData(silent: true),
        );
      default:
        return ProfilMuridScreen(
          user: _currentUser,
          totalJadwal: _jadwalList.length,
          totalMateri: _materiList.length,
          totalTugas: _tugasList.length,
          onUserUpdated: (updated) {
            setState(() => _currentUser = updated);
          },
          onRefresh: () => _loadAllData(silent: true),
        );
    }
  }

  Widget _buildBottomNavBar() {
    final items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Beranda',
      ),
      (
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        label: 'Materi',
      ),
      (
        icon: Icons.assignment_turned_in_outlined,
        activeIcon: Icons.assignment_turned_in_rounded,
        label: 'Tugas',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil',
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowSoft,
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = _selectedIndex == index;
              final item = items[index];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.softSurface
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 22,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}