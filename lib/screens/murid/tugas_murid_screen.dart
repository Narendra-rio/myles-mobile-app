import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/tugas_model.dart';
import 'detail_tugas_screen.dart';

enum _UrgensiTenggat { terlewat, mendesak, segera, normal }

class _InfoTenggatRealtime {
  final _UrgensiTenggat urgensi;
  final String labelUtama;
  final String? labelSisa;

  const _InfoTenggatRealtime({
    required this.urgensi,
    required this.labelUtama,
    this.labelSisa,
  });
}

class TugasMuridScreen extends StatefulWidget {
  final List<TugasItem> tugasList;
  final Future<void> Function({
    required int tugasId,
    required String catatanMurid,
    required String namaFileJawaban,
    String? ukuranJawaban,
  }) onSubmitTugas;
  final Future<void> Function() onRefresh;

  const TugasMuridScreen({
    super.key,
    required this.tugasList,
    required this.onSubmitTugas,
    required this.onRefresh,
  });

  @override
  State<TugasMuridScreen> createState() => _TugasMuridScreenState();
}

class _TugasMuridScreenState extends State<TugasMuridScreen> {
  String _selectedTab = 'Belum Dikerjakan';
  Timer? _realtimeTimer;

  final List<String> _tabList = [
    'Belum Dikerjakan',
    'Menunggu Nilai',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _realtimeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _realtimeTimer?.cancel();
    super.dispose();
  }

  List<TugasItem> get _filteredTugas {
    if (_selectedTab == 'Belum Dikerjakan') {
      return widget.tugasList
          .where((t) => t.status == StatusTugas.belumDikerjakan)
          .toList();
    }
    if (_selectedTab == 'Menunggu Nilai') {
      return widget.tugasList
          .where((t) => t.status == StatusTugas.menungguPenilaian)
          .toList();
    }
    return widget.tugasList
        .where((t) => t.status == StatusTugas.dinilai)
        .toList();
  }

  int _hitungJumlahTab(String tab) {
    if (tab == 'Belum Dikerjakan') {
      return widget.tugasList
          .where((t) => t.status == StatusTugas.belumDikerjakan)
          .length;
    }
    if (tab == 'Menunggu Nilai') {
      return widget.tugasList
          .where((t) => t.status == StatusTugas.menungguPenilaian)
          .length;
    }
    return widget.tugasList
        .where((t) => t.status == StatusTugas.dinilai)
        .length;
  }

  DateTime? _parseTanggalTenggat(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    final now = DateTime.now();
    final lower = text.toLowerCase();

    final jamMatch = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(text);
    final jam = jamMatch != null ? int.tryParse(jamMatch.group(1)!) ?? 23 : 23;
    final menit =
        jamMatch != null ? int.tryParse(jamMatch.group(2)!) ?? 59 : 59;

    if (lower.contains('hari ini')) {
      return DateTime(now.year, now.month, now.day, jam, menit);
    }
    if (lower.contains('besok')) {
      final besok = now.add(const Duration(days: 1));
      return DateTime(besok.year, besok.month, besok.day, jam, menit);
    }

    const bulanMap = {
      'jan': 1,
      'januari': 1,
      'feb': 2,
      'februari': 2,
      'mar': 3,
      'maret': 3,
      'apr': 4,
      'april': 4,
      'mei': 5,
      'may': 5,
      'jun': 6,
      'juni': 6,
      'jul': 7,
      'juli': 7,
      'agu': 8,
      'ags': 8,
      'agustus': 8,
      'aug': 8,
      'sep': 9,
      'september': 9,
      'okt': 10,
      'oktober': 10,
      'oct': 10,
      'nov': 11,
      'november': 11,
      'des': 12,
      'desember': 12,
      'dec': 12,
    };

    final tglMatch =
        RegExp(r'(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})').firstMatch(text);
    if (tglMatch != null) {
      final hari = int.tryParse(tglMatch.group(1)!);
      final bulanKey = tglMatch.group(2)!.toLowerCase();
      final tahun = int.tryParse(tglMatch.group(3)!);
      final bulan = bulanMap[bulanKey];
      if (hari != null && bulan != null && tahun != null) {
        return DateTime(tahun, bulan, hari, jam, menit);
      }
    }

    return DateTime.tryParse(text);
  }

  _InfoTenggatRealtime _hitungInfoTenggat(String tenggatRaw) {
    final target = _parseTanggalTenggat(tenggatRaw);
    if (target == null) {
      return _InfoTenggatRealtime(
        urgensi: _UrgensiTenggat.normal,
        labelUtama: 'Tenggat: $tenggatRaw',
      );
    }

    final now = DateTime.now();
    final diff = target.difference(now);

    if (diff.isNegative) {
      final lewat = diff.abs();
      String teksLewat;
      if (lewat.inDays >= 1) {
        teksLewat = 'Terlewat ${lewat.inDays} hari';
      } else if (lewat.inHours >= 1) {
        teksLewat = 'Terlewat ${lewat.inHours} jam';
      } else {
        teksLewat = 'Terlewat ${lewat.inMinutes.clamp(1, 59)} mnt';
      }
      return _InfoTenggatRealtime(
        urgensi: _UrgensiTenggat.terlewat,
        labelUtama: teksLewat,
        labelSisa: tenggatRaw,
      );
    }

    if (diff.inHours < 24) {
      final jam = diff.inHours;
      final mnt = diff.inMinutes % 60;
      final sisa = jam > 0
          ? 'Sisa $jam jam ${mnt > 0 ? '$mnt mnt' : ''}'.trim()
          : 'Sisa ${mnt.clamp(1, 59)} mnt';
      return _InfoTenggatRealtime(
        urgensi: _UrgensiTenggat.mendesak,
        labelUtama: sisa,
        labelSisa: tenggatRaw,
      );
    }

    if (diff.inHours < 48) {
      final jamSisa = diff.inHours - 24;
      final sisa =
          jamSisa > 0 ? 'Sisa 1 hari $jamSisa jam' : 'Tenggat: Besok';
      return _InfoTenggatRealtime(
        urgensi: _UrgensiTenggat.segera,
        labelUtama: sisa,
        labelSisa: tenggatRaw,
      );
    }

    return _InfoTenggatRealtime(
      urgensi: _UrgensiTenggat.normal,
      labelUtama: 'Tenggat: $tenggatRaw',
      labelSisa: 'Sisa ${diff.inDays} hari',
    );
  }

  String _bersihkanInstruksiRingkas(String raw) {
    const marker = '\n\nTautan Soal: ';
    final idx = raw.indexOf(marker);
    return idx == -1 ? raw : raw.substring(0, idx).trim();
  }

  Future<void> _openDetailTugas(TugasItem item) async {
    final hasil = await Navigator.push<HasilPengumpulanTugas>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTugasScreen(tugas: item),
      ),
    );
    if (hasil != null) {
      await widget.onSubmitTugas(
        tugasId: item.id,
        catatanMurid: hasil.catatanMurid,
        namaFileJawaban: hasil.namaFileJawaban ?? '',
        ukuranJawaban: hasil.ukuranFileJawaban,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarTugas = _filteredTugas;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: widget.onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tugas & Evaluasi',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Selesaikan latihan dan tugas dari gurumu',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textMuted,
                ),
              ),

              const SizedBox(height: 16),

              // Filter Status Berbentuk Oval
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _tabList[index];
                    final isSelected = _selectedTab == label;
                    final count = _hitungJumlahTab(label);

                    return GestureDetector(
                      onTap: () => setState(() => _selectedTab = label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.softSurface,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: isSelected
                              ? const [
                                  BoxShadow(
                                    color: AppColors.shadowPrimary,
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                            if (count > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withAlpha(50)
                                      : AppColors.card,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$count',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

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
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.softSurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.assignment_turned_in_outlined,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _pesanKosong(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ],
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
    );
  }

  String _pesanKosong() {
    if (_selectedTab == 'Belum Dikerjakan') {
      return 'Tidak ada tugas yang tertunda.\nSemua tugas dari gurumu sudah selesai dikerjakan!';
    }
    if (_selectedTab == 'Menunggu Nilai') {
      return 'Belum ada tugas yang sedang menunggu penilaian guru.';
    }
    return 'Belum ada tugas yang selesai dinilai.';
  }

  Widget _buildTugasCard(TugasItem item) {
    final isBelum = item.status == StatusTugas.belumDikerjakan;
    final isMenunggu = item.status == StatusTugas.menungguPenilaian;
    final isSelesai = item.status == StatusTugas.dinilai;

    final infoTenggat = _hitungInfoTenggat(item.tenggat);
    final isUrgent = isBelum &&
        (infoTenggat.urgensi == _UrgensiTenggat.terlewat ||
            infoTenggat.urgensi == _UrgensiTenggat.mendesak ||
            infoTenggat.urgensi == _UrgensiTenggat.segera);

    Color? accentBorderColor;
    Color mapelBgColor = AppColors.softIndigo;
    Color mapelTextColor = AppColors.primary;
    Color deadlineColor = AppColors.textMuted;
    IconData deadlineIcon = Icons.calendar_today_outlined;

    if (isBelum) {
      if (infoTenggat.urgensi == _UrgensiTenggat.terlewat) {
        accentBorderColor = AppColors.error;
        mapelBgColor = const Color(0xFFFEE2E2);
        mapelTextColor = AppColors.error;
        deadlineColor = AppColors.error;
        deadlineIcon = Icons.error_outline_rounded;
      } else if (infoTenggat.urgensi == _UrgensiTenggat.mendesak ||
          infoTenggat.urgensi == _UrgensiTenggat.segera) {
        accentBorderColor = AppColors.accent;
        mapelBgColor = AppColors.softSurface;
        mapelTextColor = AppColors.textPrimary;
        deadlineColor = const Color(0xFFD97706);
        deadlineIcon = Icons.access_time_rounded;
      }
    } else if (isMenunggu) {
      accentBorderColor = AppColors.primary;
      mapelBgColor = AppColors.softIndigo;
      mapelTextColor = AppColors.primary;
      deadlineColor = AppColors.primary;
      deadlineIcon = Icons.hourglass_top_rounded;
    } else if (isSelesai) {
      accentBorderColor = AppColors.success;
      mapelBgColor = const Color(0xFFDCFCE7);
      mapelTextColor = AppColors.success;
      deadlineColor = AppColors.success;
      deadlineIcon = Icons.check_circle_outline_rounded;
    }

    Color btnBgColor;
    Color btnTextColor;
    String btnLabel;

    if (isBelum) {
      btnLabel = 'Kerjakan';
      if (infoTenggat.urgensi == _UrgensiTenggat.terlewat) {
        btnBgColor = AppColors.error;
        btnTextColor = Colors.white;
      } else if (isUrgent) {
        btnBgColor = AppColors.accent;
        btnTextColor = AppColors.textPrimary;
      } else {
        btnBgColor = AppColors.primary;
        btnTextColor = Colors.white;
      }
    } else if (isMenunggu) {
      btnLabel = 'Detail';
      btnBgColor = AppColors.softIndigo;
      btnTextColor = AppColors.primary;
    } else {
      btnLabel = 'Lihat Nilai';
      btnBgColor = const Color(0xFFDCFCE7);
      btnTextColor = AppColors.success;
    }

    final instruksiRingkas = _bersihkanInstruksiRingkas(item.instruksi);

    return GestureDetector(
      onTap: () => _openDetailTugas(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowSoft,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              border: accentBorderColor != null
                  ? Border(
                      left: BorderSide(color: accentBorderColor, width: 5),
                    )
                  : null,
            ),
            padding: EdgeInsets.fromLTRB(
              accentBorderColor != null ? 14 : 16,
              16,
              16,
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: mapelBgColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.mataPelajaran,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: mapelTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(deadlineIcon, size: 14, color: deadlineColor),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              isBelum
                                  ? infoTenggat.labelUtama
                                  : (isMenunggu
                                      ? 'Terkumpul'
                                      : 'Nilai ${item.nilai ?? '-'}'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: deadlineColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 11),

                Text(
                  item.judul,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  instruksiRingkas,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),

                if (isBelum && infoTenggat.labelSisa != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Batas: ${item.tenggat}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ] else if (isMenunggu &&
                    item.waktuDikumpulkan != null &&
                    item.waktuDikumpulkan!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Dikumpulkan: ${item.waktuDikumpulkan}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ] else if (isSelesai &&
                    item.tanggalDinilai != null &&
                    item.tanggalDinilai!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Dinilai: ${item.tanggalDinilai}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Oleh ${item.namaGuru}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: btnBgColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        btnLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: btnTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}