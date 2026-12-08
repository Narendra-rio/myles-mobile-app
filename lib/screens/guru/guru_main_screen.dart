import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/dummy_auth.dart';
import '../../models/guru_data_model.dart';
import '../../services/api_service.dart';
import 'beranda_guru_screen.dart';
import 'materi_guru_screen.dart';
import 'profil_guru_screen.dart';
import 'tugas_guru_screen.dart';

class GuruMainScreen extends StatefulWidget {
  final RegisteredUser user;

  const GuruMainScreen({super.key, required this.user});

  @override
  State<GuruMainScreen> createState() => _GuruMainScreenState();
}

class _GuruMainScreenState extends State<GuruMainScreen> {
  late RegisteredUser _currentUser;
  int _selectedIndex = 0;

  bool _isLoading = true;
  String? _errorMessage;

  List<MuridProfile> _muridList = [];
  List<JadwalGuruItem> _jadwalList = [];
  List<MateriGuruItem> _materiList = [];
  List<TugasGuruItem> _tugasList = [];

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
        ApiService.getStudents(),
        ApiService.getSchedules(role: 'guru', userId: _currentUser.id),
        ApiService.getMaterials(role: 'guru', userId: _currentUser.id),
        ApiService.getAssignments(role: 'guru', userId: _currentUser.id),
      ]);

      if (!mounted) return;

      setState(() {
        _muridList = results[0]
            .map((e) => MuridProfile.fromJson(e as JsonMap))
            .toList();
        _jadwalList = results[1]
            .map((e) => JadwalGuruItem.fromJson(e as JsonMap))
            .toList();
        _materiList = results[2]
            .map((e) => MateriGuruItem.fromJson(e as JsonMap))
            .toList();
        _tugasList = results[3]
            .map((e) => TugasGuruItem.fromJson(e as JsonMap))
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

  Future<void> _handleAddJadwal(JadwalGuruItem item) async {
    try {
      await ApiService.createSchedule({
        'guru_id': _currentUser.id,
        'murid_id': item.murid.id,
        'mata_pelajaran': item.mataPelajaran,
        'topik': item.topik,
        'hari': item.hari,
        'jam_mulai': item.jamMulai,
        'jam_selesai': item.jamSelesai,
        'catatan_persiapan': item.catatanPersiapan,
      });
      await _loadAllData(silent: true);
      _showSnack('Jadwal mengajar berhasil ditambahkan!');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleToggleStatusJadwal(int jadwalId) async {
    final index = _jadwalList.indexWhere((e) => e.id == jadwalId);
    if (index == -1) return;

    final current = _jadwalList[index];
    final nextStatus =
        current.status == StatusJadwal.selesai ? 'terjadwal' : 'selesai';

    try {
      await ApiService.updateScheduleStatus(jadwalId, nextStatus);
      await _loadAllData(silent: true);
      _showSnack(
        nextStatus == 'selesai'
            ? 'Sesi les ditandai selesai.'
            : 'Status sesi dikembalikan ke terjadwal.',
      );
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleAddMateri(MateriGuruItem item) async {
    try {
      await ApiService.createMaterial({
        'guru_id': _currentUser.id,
        'murid_id': item.murid.id,
        'mata_pelajaran': item.mataPelajaran,
        'judul': item.judul,
        'ringkasan': item.ringkasan,
        'file_pdf_name': item.namaFilePdf,
        'tautan_video': item.tautanVideo,
        'tanggal_label': item.tanggal,
      });
      await _loadAllData(silent: true);
      _showSnack('Materi berhasil dikirim ke ${item.murid.namaSingkat}!');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleDeleteMateri(int materiId) async {
    try {
      await ApiService.deleteMaterial(materiId);
      await _loadAllData(silent: true);
      _showSnack('Materi berhasil dihapus.');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleAddTugas(TugasGuruItem item) async {
    try {
      await ApiService.createAssignment({
        'guru_id': _currentUser.id,
        'murid_id': item.murid.id,
        'mata_pelajaran': item.mataPelajaran,
        'judul': item.judul,
        'instruksi': item.instruksi,
        'tenggat': item.tenggat,
        'file_soal_name': item.namaFileSoal,
      });
      await _loadAllData(silent: true);
      _showSnack('Tugas berhasil dikirim ke ${item.murid.namaSingkat}!');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleGradeTugas(
    int tugasId,
    int nilai,
    String catatanGuru,
  ) async {
    final now = DateTime.now();
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final tanggalLabel = '${now.day} ${bulan[now.month - 1]} ${now.year}';

    try {
      await ApiService.gradeAssignment(tugasId, {
        'nilai': nilai,
        'catatan_guru': catatanGuru,
        'tanggal_dinilai': tanggalLabel,
      });
      await _loadAllData(silent: true);
      _showSnack('Nilai ($nilai) berhasil disimpan!');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  Future<void> _handleDeleteTugas(int tugasId) async {
    try {
      await ApiService.deleteAssignment(tugasId);
      await _loadAllData(silent: true);
      _showSnack('Tugas berhasil dihapus.');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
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
        child: CircularProgressIndicator(color: AppColors.primary),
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
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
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
        return BerandaGuruScreen(
          user: _currentUser,
          muridList: _muridList,
          jadwalList: _jadwalList,
          onAddJadwal: _handleAddJadwal,
          onToggleStatusJadwal: _handleToggleStatusJadwal,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
          onRefresh: () => _loadAllData(silent: true),
        );
      case 1:
        return MateriGuruScreen(
          user: _currentUser,
          muridList: _muridList,
          materiList: _materiList,
          onAddMateri: _handleAddMateri,
          onDeleteMateri: _handleDeleteMateri,
          onRefresh: () => _loadAllData(silent: true),
        );
case 2:
        return TugasGuruScreen(
          user: _currentUser,
          muridList: _muridList,
          tugasList: _tugasList,
          jadwalList: _jadwalList,
          onAddTugas: _handleAddTugas,
          onGradeTugas: _handleGradeTugas,
          onDeleteTugas: _handleDeleteTugas,
          onRefresh: () => _loadAllData(silent: true),
        );
      default:
        return ProfilGuruScreen(
          user: _currentUser,
          totalMurid: _muridList.length,
          totalJadwal: _jadwalList.length,
          totalTugas: _tugasList.length,
          onUserUpdated: (updated) {
            setState(() => _currentUser = updated);
          },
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