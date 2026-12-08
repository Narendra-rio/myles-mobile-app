import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/jadwal_model.dart';
import '../../models/materi_model.dart';
import 'detail_materi_screen.dart';

class MateriMuridScreen extends StatefulWidget {
  final List<MateriItem> materiList;
  final List<JadwalMuridItem> jadwalList;
  final List<String> mapelDiambil;
  final Future<void> Function() onRefresh;

  const MateriMuridScreen({
    super.key,
    required this.materiList,
    this.jadwalList = const [],
    this.mapelDiambil = const [],
    required this.onRefresh,
  });

  @override
  State<MateriMuridScreen> createState() => _MateriMuridScreenState();
}

class _MateriMuridScreenState extends State<MateriMuridScreen> {
  String _selectedMapel = 'Semua';

  List<String> get _filterMapelList {
    final mapelSet = <String>{};

    for (final m in widget.mapelDiambil) {
      final clean = m.trim();
      if (clean.isNotEmpty) mapelSet.add(clean);
    }
    for (final j in widget.jadwalList) {
      final clean = j.mataPelajaran.trim();
      if (clean.isNotEmpty && clean != '-') mapelSet.add(clean);
    }
    for (final m in widget.materiList) {
      final clean = m.mataPelajaran.trim();
      if (clean.isNotEmpty && clean != '-') mapelSet.add(clean);
    }

    return ['Semua', ...mapelSet];
  }

  List<MateriItem> get _filteredMateri {
    final activeFilter =
        _filterMapelList.contains(_selectedMapel) ? _selectedMapel : 'Semua';
    if (activeFilter == 'Semua') return widget.materiList;
    return widget.materiList
        .where(
          (m) =>
              m.mataPelajaran.trim().toLowerCase() ==
              activeFilter.toLowerCase(),
        )
        .toList();
  }

  IconData _iconUntukMapel(String mapel) {
    final lower = mapel.toLowerCase();
    if (lower.contains('matematika') || lower.contains('kalkulus')) {
      return Icons.calculate_rounded;
    }
    if (lower.contains('ipa') ||
        lower.contains('fisika') ||
        lower.contains('kimia') ||
        lower.contains('biologi')) {
      return Icons.science_rounded;
    }
    if (lower.contains('inggris') || lower.contains('bahasa')) {
      return Icons.menu_book_rounded;
    }
    if (lower.contains('pemrograman') ||
        lower.contains('informatika') ||
        lower.contains('komputer') ||
        lower.contains('coding')) {
      return Icons.code_rounded;
    }
    if (lower.contains('ips') ||
        lower.contains('ekonomi') ||
        lower.contains('geografi')) {
      return Icons.public_rounded;
    }
    return Icons.auto_stories_rounded;
  }

  void _openDetailMateri(MateriItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailMateriScreen(
          materi: item,
          iconMapel: _iconUntukMapel(item.mataPelajaran),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterList = _filterMapelList;
    final activeFilter =
        filterList.contains(_selectedMapel) ? _selectedMapel : 'Semua';
    final daftarMateri = _filteredMateri;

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
                'Materi Belajar',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Akses modul dan rangkuman dari gurumu',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textMuted,
                ),
              ),

              const SizedBox(height: 16),

              // Filter Mata Pelajaran Murid
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filterList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = filterList[index];
                    final isSelected = activeFilter == label;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMapel = label),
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

              if (daftarMateri.isEmpty)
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
                    'Belum ada materi pada mata pelajaran ini.\nMateri yang dikirim gurumu akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                )
              else
                ...List.generate(daftarMateri.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildMateriCard(daftarMateri[index], index),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMateriCard(MateriItem item, int index) {
    final isYellowBox = index % 2 == 0;
    final boxColor = isYellowBox ? AppColors.softSurface : AppColors.softIndigo;
    final iconColor = isYellowBox ? AppColors.textPrimary : AppColors.primary;

    return GestureDetector(
      onTap: () => _openDetailMateri(item),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: boxColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _iconUntukMapel(item.mataPelajaran),
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softIndigo,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.mataPelajaran,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.ringkasan,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.namaGuru} • ${item.tanggal}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Baca',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}