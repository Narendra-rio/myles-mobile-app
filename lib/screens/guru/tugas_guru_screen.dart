import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/dummy_auth.dart';
import '../../models/guru_data_model.dart';
import 'periksa_tugas_screen.dart';
import 'rekap_nilai_screen.dart';
import 'tambah_tugas_screen.dart';

class TugasGuruScreen extends StatefulWidget {
  final RegisteredUser user;
  final List<MuridProfile> muridList;
  final List<TugasGuruItem> tugasList;
  final List<JadwalGuruItem> jadwalList;
  final ValueChanged<TugasGuruItem> onAddTugas;
  final void Function(int tugasId, int nilai, String catatan)? onGradeTugas;
  final ValueChanged<int>? onDeleteTugas;
  final VoidCallback? onOpenRekapNilai;
  final Future<void> Function() onRefresh;

  const TugasGuruScreen({
    super.key,
    required this.user,
    required this.muridList,
    required this.tugasList,
    this.jadwalList = const [],
    required this.onAddTugas,
    this.onGradeTugas,
    this.onDeleteTugas,
    this.onOpenRekapNilai,
    required this.onRefresh,
  });

  @override
  State<TugasGuruScreen> createState() => _TugasGuruScreenState();
}

class _TugasGuruScreenState extends State<TugasGuruScreen> {
  String _selectedFilter = 'Semua';

  final List<String> _filterList = [
    'Semua',
    'Perlu Dinilai',
    'Menunggu',
    'Selesai',
  ];

  List<TugasGuruItem> get _filteredTugas {
    if (_selectedFilter == 'Semua') return widget.tugasList;
    if (_selectedFilter == 'Perlu Dinilai') {
      return widget.tugasList
          .where((t) => t.status == StatusTugasGuru.perluDinilai)
          .toList();
    }
    if (_selectedFilter == 'Menunggu') {
      return widget.tugasList
          .where((t) => t.status == StatusTugasGuru.menunggu)
          .toList();
    }
    return widget.tugasList
        .where((t) => t.status == StatusTugasGuru.selesai)
        .toList();
  }

  ({String teksInstruksi, String? tautanSoal}) _parseInstruksi(
    String rawInstruksi,
  ) {
    const marker = '\n\nTautan Soal: ';
    final idx = rawInstruksi.indexOf(marker);
    if (idx == -1) {
      return (teksInstruksi: rawInstruksi, tautanSoal: null);
    }
    final teks = rawInstruksi.substring(0, idx).trim();
    final link = rawInstruksi.substring(idx + marker.length).trim();
    return (
      teksInstruksi: teks,
      tautanSoal: link.isEmpty ? null : link,
    );
  }

  Future<void> _openTambahTugas() async {
    final newTugas = await Navigator.push<TugasGuruItem>(
      context,
      MaterialPageRoute(
        builder: (_) => TambahTugasScreen(
          muridList: widget.muridList,
          jadwalList: widget.jadwalList,
          defaultMapel: widget.user.listBidangMengajar.first,
          mapelList: widget.user.listBidangMengajar,
        ),
      ),
    );
    if (newTugas != null) {
      widget.onAddTugas(newTugas);
    }
  }

  Future<void> _openPeriksaTugas(TugasGuruItem item) async {
    final hasil = await Navigator.push<HasilPenilaianTugas>(
      context,
      MaterialPageRoute(
        builder: (_) => PeriksaTugasScreen(tugas: item),
      ),
    );
    if (hasil != null) {
      widget.onGradeTugas?.call(item.id, hasil.nilai, hasil.catatan);
    }
  }

  void _handleOpenRekap() {
    if (widget.onOpenRekapNilai != null) {
      widget.onOpenRekapNilai!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RekapNilaiScreen(
          muridList: widget.muridList,
          tugasList: widget.tugasList,
        ),
      ),
    );
  }

  void _showDetailTugasSheet(TugasGuruItem item) {
    final parsed = _parseInstruksi(item.instruksi);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted.withAlpha(76),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${item.murid.namaSingkat} • ${item.murid.jenjang}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      _buildStatusBadge(item),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.mataPelajaran} • Tenggat: ${item.tenggat}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    parsed.teksInstruksi,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                  if (item.namaFileSoal != null &&
                      item.namaFileSoal!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.namaFileSoal!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (parsed.tautanSoal != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.link_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              parsed.tautanSoal!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (item.catatanMurid != null &&
                      item.catatanMurid!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6FB),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Catatan Murid: "${item.catatanMurid}"',
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                  if (item.catatanGuru != null &&
                      item.catatanGuru!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Catatan Evaluasi Guru: ${item.catatanGuru}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarTugas = _filteredTugas;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: widget.onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    const Text(
                      'Tugas & Penilaian',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pantau dan periksa tugas tiap murid',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Banner Lihat Rekap Nilai Semua Murid
                    GestureDetector(
                      onTap: _handleOpenRekap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.bar_chart_rounded,
                              color: AppColors.primary,
                              size: 21,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Lihat Rekap Nilai Semua Murid',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Filter Status
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filterList.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final label = _filterList[index];
                          final isSelected = _selectedFilter == label;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedFilter = label),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.softSurface,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Daftar Tugas
                    if (daftarTugas.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowSoft,
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Belum ada tugas pada kategori ini.\nTekan tombol + Tugas untuk membuat penugasan baru.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            height: 1.45,
                          ),
                        ),
                      )
                    else
                      ...daftarTugas.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _buildTugasCard(item),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Tombol Kuning + Tugas
          Positioned(
            right: 20,
            bottom: 14,
            child: GestureDetector(
              onTap: _openTambahTugas,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40FFC107),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Tugas',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTugasCard(TugasGuruItem item) {
    final isSelesai = item.status == StatusTugasGuru.selesai;
    final isPerluDinilai = item.status == StatusTugasGuru.perluDinilai;

    final infoWaktu = isSelesai
        ? '${item.mataPelajaran} • Dinilai ${item.tanggalDinilai ?? item.tenggat}'
        : '${item.mataPelajaran} • Tenggat: ${item.tenggat}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowSoft,
            blurRadius: 14,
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
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '${item.murid.namaSingkat} • ${item.murid.jenjang}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onSelected: (value) {
                  if (value == 'detail') {
                    _showDetailTugasSheet(item);
                  } else if (value == 'periksa') {
                    _openPeriksaTugas(item);
                  } else if (value == 'hapus') {
                    widget.onDeleteTugas?.call(item.id);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'detail',
                    child: Text('Lihat Detail'),
                  ),
                  if (!isSelesai)
                    const PopupMenuItem(
                      value: 'periksa',
                      child: Text('Periksa & Beri Nilai'),
                    ),
                  if (widget.onDeleteTugas != null)
                    const PopupMenuItem(
                      value: 'hapus',
                      child: Text(
                        'Hapus Tugas',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            item.judul,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            infoWaktu,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusBadge(item),
              GestureDetector(
                onTap: () {
                  if (isPerluDinilai) {
                    _openPeriksaTugas(item);
                  } else {
                    _showDetailTugasSheet(item);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isPerluDinilai ? AppColors.primary : AppColors.softIndigo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPerluDinilai
                        ? 'Periksa'
                        : (isSelesai ? 'Detail' : 'Lihat Soal'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isPerluDinilai ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(TugasGuruItem item) {
    if (item.status == StatusTugasGuru.perluDinilai) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.softSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 14,
              color: AppColors.textPrimary,
            ),
            SizedBox(width: 5),
            Text(
              'Perlu Dinilai',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    if (item.status == StatusTugasGuru.selesai) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 14,
              color: AppColors.success,
            ),
            const SizedBox(width: 5),
            Text(
              'Selesai • Nilai ${item.nilai ?? '-'}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Menunggu Jawaban',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}