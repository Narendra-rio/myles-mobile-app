import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_theme.dart';
import '../../models/tugas_model.dart';

class HasilPengumpulanTugas {
  final String catatanMurid;
  final String? namaFileJawaban;
  final String? ukuranFileJawaban;

  const HasilPengumpulanTugas({
    required this.catatanMurid,
    this.namaFileJawaban,
    this.ukuranFileJawaban,
  });
}

class DetailTugasScreen extends StatefulWidget {
  final TugasItem tugas;

  const DetailTugasScreen({
    super.key,
    required this.tugas,
  });

  @override
  State<DetailTugasScreen> createState() => _DetailTugasScreenState();
}

class _DetailTugasScreenState extends State<DetailTugasScreen> {
  late final TextEditingController _jawabanController;
  String? _selectedFileName;
  String? _selectedFileSize;
  Timer? _realtimeTimer;

  bool get _isEditable => widget.tugas.status == StatusTugas.belumDikerjakan;

  @override
  void initState() {
    super.initState();
    _jawabanController = TextEditingController(
      text: widget.tugas.catatanMurid ?? '',
    );
    _selectedFileName = widget.tugas.namaFileJawaban;

    _realtimeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _realtimeTimer?.cancel();
    _jawabanController.dispose();
    super.dispose();
  }

  ({String teksInstruksi, String? tautanSoal}) _parseInstruksi(String raw) {
    const marker = '\n\nTautan Soal: ';
    final idx = raw.indexOf(marker);
    if (idx == -1) {
      return (teksInstruksi: raw, tautanSoal: null);
    }
    final teks = raw.substring(0, idx).trim();
    final link = raw.substring(idx + marker.length).trim();
    return (
      teksInstruksi: teks,
      tautanSoal: link.isEmpty ? null : link,
    );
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

  ({String label, Color bg, Color fg}) _badgeTenggatRealtime() {
    if (widget.tugas.status == StatusTugas.dinilai) {
      return (
        label: 'Selesai • Nilai ${widget.tugas.nilai ?? '-'}',
        bg: const Color(0xFFDCFCE7),
        fg: AppColors.success,
      );
    }
    if (widget.tugas.status == StatusTugas.menungguPenilaian) {
      return (
        label: 'Menunggu Nilai',
        bg: AppColors.softIndigo,
        fg: AppColors.primary,
      );
    }

    final target = _parseTanggalTenggat(widget.tugas.tenggat);
    if (target == null) {
      return (
        label: 'Tenggat: ${widget.tugas.tenggat}',
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFFB91C1C),
      );
    }

    final diff = target.difference(DateTime.now());
    if (diff.isNegative) {
      final lewat = diff.abs();
      final teks = lewat.inDays >= 1
          ? 'Terlewat ${lewat.inDays} hari'
          : (lewat.inHours >= 1
              ? 'Terlewat ${lewat.inHours} jam'
              : 'Terlewat ${lewat.inMinutes.clamp(1, 59)} mnt');
      return (
        label: teks,
        bg: const Color(0xFFFEE2E2),
        fg: AppColors.error,
      );
    }

    if (diff.inHours < 24) {
      final jam = diff.inHours;
      final mnt = diff.inMinutes % 60;
      final sisa = jam > 0
          ? 'Sisa $jam jam ${mnt > 0 ? '$mnt mnt' : ''}'.trim()
          : 'Sisa ${mnt.clamp(1, 59)} mnt';
      return (
        label: sisa,
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFFB91C1C),
      );
    }

    if (diff.inHours < 48) {
      return (
        label: 'Tenggat: ${widget.tugas.tenggat}',
        bg: const Color(0xFFFEF3C7),
        fg: const Color(0xFFB45309),
      );
    }

    return (
      label: 'Sisa ${diff.inDays} hari',
      bg: AppColors.softIndigo,
      fg: AppColors.primary,
    );
  }

  Future<void> _pickFileFromDevice() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result.isEmpty) return;

      final file = result.single;
      final byteLength = (await file.length()) ?? 0;
      final sizeInMb = byteLength / (1024 * 1024);

      if (sizeInMb > 10) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran file melebihi batas maksimal 10 MB.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final ext = file.name.contains('.')
          ? file.name.split('.').last.toUpperCase()
          : 'FILE';

      setState(() {
        _selectedFileName = file.name;
        if (byteLength > 0) {
          final sizeStr = sizeInMb >= 1
              ? '${sizeInMb.toStringAsFixed(1)} MB'
              : '${(byteLength / 1024).toStringAsFixed(0)} KB';
          _selectedFileSize = '$ext • $sizeStr';
        } else {
          _selectedFileSize = ext;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih file: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _salinTautan(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    _showSnack('Tautan soal disalin ke clipboard.');
  }

  void _handleKirimTugas() {
    final teksJawaban = _jawabanController.text.trim();
    final adaFile = _selectedFileName != null && _selectedFileName!.isNotEmpty;

    if (teksJawaban.isEmpty && !adaFile) {
      _showSnack(
        'Tulis jawaban/tautan atau unggah file jawaban terlebih dahulu.',
        isError: true,
      );
      return;
    }

    Navigator.pop(
      context,
      HasilPengumpulanTugas(
        catatanMurid: teksJawaban,
        namaFileJawaban: _selectedFileName,
        ukuranFileJawaban: _selectedFileSize,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tugas = widget.tugas;
    final parsed = _parseInstruksi(tugas.instruksi);
    final badgeTenggat = _badgeTenggatRealtime();
    final adaFileSoal =
        tugas.namaFileSoal != null && tugas.namaFileSoal!.trim().isNotEmpty;
    final isSelesai = tugas.status == StatusTugas.dinilai;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 8),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.card,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowSoft,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 21,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Detail Tugas',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Badge Mapel & Tenggat Real-Time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softSurface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD97706),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                tugas.mataPelajaran,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeTenggat.bg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.alarm_rounded,
                                  size: 14,
                                  color: badgeTenggat.fg,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    badgeTenggat.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: badgeTenggat.fg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Text(
                      tugas.judul,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.school_outlined,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Oleh ${tugas.namaGuru} • Tenggat ${tugas.tenggat}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Kartu 1: Instruksi Tugas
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
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.softIndigo,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Instruksi Tugas',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            parsed.teksInstruksi,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                              height: 1.55,
                            ),
                          ),

                          if (adaFileSoal) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.picture_as_pdf_rounded,
                                      color: AppColors.error,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tugas.namaFileSoal!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const Text(
                                          'Dokumen Soal • PDF',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _showSnack(
                                      'Mengunduh ${tugas.namaFileSoal}...',
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.softIndigo,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.download_rounded,
                                            size: 15,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Unduh',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.softIndigo,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.link_rounded,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Tautan Soal / Referensi',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          parsed.tautanSoal!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () =>
                                        _salinTautan(parsed.tautanSoal!),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Salin',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Kartu Hasil Evaluasi Guru (Muncul jika tugas sudah dinilai)
                    if (isSelesai) ...[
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
                                  'Hasil Evaluasi Guru',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${tugas.nilai ?? '-'} / 100',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (tugas.catatanGuru != null &&
                                tugas.catatanGuru!.trim().isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  tugas.catatanGuru!,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Kartu 2: Jawaban Kamu (Teks/Link & Unggah File)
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
                              Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: AppColors.softSurface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      color: Color(0xFFB45309),
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Jawaban Kamu',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _isEditable
                                      ? AppColors.softIndigo
                                      : const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _isEditable ? 'Draf' : 'Terkirim',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _isEditable
                                        ? AppColors.primary
                                        : AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Catatan / Jawaban Teks / Tautan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _jawabanController,
                            readOnly: !_isEditable,
                            maxLines: 4,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              height: 1.45,
                            ),
                            decoration: InputDecoration(
                              hintText: _isEditable
                                  ? 'Tulis jawaban, catatan, atau tempel tautan untuk gurumu di sini...'
                                  : 'Tidak ada jawaban teks.',
                              hintStyle: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textMuted,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF4F6FB),
                              contentPadding: const EdgeInsets.all(14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          const Text(
                            'Lampiran File (PDF / Foto Jawaban)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (_isEditable)
                            GestureDetector(
                              onTap: _pickFileFromDevice,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 22,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAFBFF),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.primary.withAlpha(70),
                                    width: 1.3,
                                  ),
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
                                        Icons.cloud_upload_outlined,
                                        color: AppColors.textPrimary,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Unggah File PDF atau Foto',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Format: PDF, JPG, PNG (Maks. 10 MB)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          if (_selectedFileName != null &&
                              _selectedFileName!.isNotEmpty) ...[
                            if (_isEditable) const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.softIndigo,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _selectedFileName!
                                              .toLowerCase()
                                              .endsWith('.pdf')
                                          ? Icons.picture_as_pdf_rounded
                                          : Icons.image_outlined,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedFileName!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _isEditable
                                              ? '${_selectedFileSize ?? 'Berkas'} • Siap dikirim'
                                              : 'Berkas jawaban terkirim',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_isEditable)
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => setState(() {
                                        _selectedFileName = null;
                                        _selectedFileSize = null;
                                      }),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ] else if (!_isEditable) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'Tidak ada berkas file yang dilampirkan.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    if (_isEditable) ...[
                      const SizedBox(height: 22),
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
                        child: ElevatedButton(
                          onPressed: _handleKirimTugas,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Kirim Tugas',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.send_rounded, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}