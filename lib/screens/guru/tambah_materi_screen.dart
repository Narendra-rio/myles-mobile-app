import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/guru_data_model.dart';

class TambahMateriScreen extends StatefulWidget {
  final List<MuridProfile> muridList;
  final String defaultMapel;
  final List<String>? mapelList;

  const TambahMateriScreen({
    super.key,
    required this.muridList,
    required this.defaultMapel,
    this.mapelList,
  });

  @override
  State<TambahMateriScreen> createState() => _TambahMateriScreenState();
}

class _TambahMateriScreenState extends State<TambahMateriScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _ringkasanController = TextEditingController();
  final _videoController = TextEditingController();

  MuridProfile? _selectedMurid;
  late String _selectedMapel;
  late List<String> _daftarMapel;

  String? _selectedPdfName;
  String? _selectedPdfSize;

  @override
  void initState() {
    super.initState();
    if (widget.muridList.isNotEmpty) {
      _selectedMurid = widget.muridList.first;
    }

    final sumberMapel =
        (widget.mapelList != null && widget.mapelList!.isNotEmpty)
            ? widget.mapelList!
            : [widget.defaultMapel];
    _daftarMapel = sumberMapel.toSet().toList();
    _selectedMapel = _daftarMapel.first;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _ringkasanController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  String _getTanggalLabel() {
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
    return '${now.day} ${bulan[now.month - 1]} ${now.year}';
  }

  Future<void> _pickPdfFromDevice() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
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

      setState(() {
        _selectedPdfName = file.name;
        if (byteLength > 0) {
          _selectedPdfSize = sizeInMb >= 1
              ? '${sizeInMb.toStringAsFixed(1)} MB'
              : '${(byteLength / 1024).toStringAsFixed(0)} KB';
        } else {
          _selectedPdfSize = 'Dokumen PDF';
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

  void _handleSave() {
    if (_selectedMurid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data murid yang tersedia.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final videoUrl = _videoController.text.trim();
    final newMateri = MateriGuruItem(
      murid: _selectedMurid!,
      mataPelajaran: _selectedMapel,
      judul: _judulController.text.trim(),
      ringkasan: _ringkasanController.text.trim(),
      tanggal: _getTanggalLabel(),
      namaFilePdf: _selectedPdfName,
      tautanVideo: videoUrl.isEmpty ? null : videoUrl,
    );

    Navigator.pop(context, newMateri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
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
                  const SizedBox(width: 14),
                  const Text(
                    'Tambah Materi',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Kartu 1: Detail Materi Les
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
                                  'Detail Materi Les',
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
                                    color: AppColors.softSurface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Wajib diisi',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF92400E),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Pilih Murid
                            _buildLabel('Pilih Murid'),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<MuridProfile>(
                                  value: _selectedMurid,
                                  isExpanded: true,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textMuted,
                                  ),
                                  hint: const Text('Belum ada murid terdaftar'),
                                  items: widget.muridList.map((murid) {
                                    return DropdownMenuItem<MuridProfile>(
                                      value: murid,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: const BoxDecoration(
                                              color: AppColors.softSurface,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.person_rounded,
                                              size: 18,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              '${murid.nama} • ${murid.jenjang}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedMurid = val),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Mata Pelajaran (Dropdown Pilih Mapel Guru)
                            _buildLabel('Mata Pelajaran'),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedMapel,
                                  isExpanded: true,
                                  icon: const Icon(
                                    Icons.calculate_outlined,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  items: _daftarMapel.map((mapel) {
                                    return DropdownMenuItem<String>(
                                      value: mapel,
                                      child: Text(
                                        mapel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedMapel = val);
                                    }
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Judul Materi
                            _buildLabel('Judul Materi'),
                            TextFormField(
                              controller: _judulController,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Judul materi wajib diisi'
                                  : null,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Contoh: Modul Integral Tak Tentu & Soal',
                                hintStyle: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF4F6FB),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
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

                            const SizedBox(height: 16),

                            // Ringkasan / Catatan Belajar
                            _buildLabel('Ringkasan / Catatan Belajar'),
                            TextFormField(
                              controller: _ringkasanController,
                              maxLines: 4,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Ringkasan materi wajib diisi'
                                  : null,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Tulis ringkasan konsep atau catatan belajar untuk murid...',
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
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Kartu 2: Lampiran Materi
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
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Lampiran Materi',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Icon(
                                  Icons.attach_file_rounded,
                                  size: 20,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Kotak Unggah File PDF dari Perangkat
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6FB),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: const BoxDecoration(
                                      color: AppColors.softSurface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.upload_file_rounded,
                                      color: AppColors.primary,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedPdfName ?? 'Unggah File PDF',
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
                                          _selectedPdfSize != null
                                              ? 'PDF • $_selectedPdfSize'
                                              : 'Format PDF, maksimal 10 MB',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (_selectedPdfName != null)
                                    IconButton(
                                      onPressed: () => setState(() {
                                        _selectedPdfName = null;
                                        _selectedPdfSize = null;
                                      }),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  GestureDetector(
                                    onTap: _pickPdfFromDevice,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.card,
                                        borderRadius: BorderRadius.circular(14),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: AppColors.shadowSoft,
                                            blurRadius: 6,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        _selectedPdfName != null
                                            ? 'Ganti'
                                            : 'Pilih File',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Tautan Video / Referensi
                            _buildLabel('Tautan Video / Referensi'),
                            TextFormField(
                              controller: _videoController,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Tempel tautan YouTube atau referensi...',
                                hintStyle: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF4F6FB),
                                prefixIcon: const Icon(
                                  Icons.link_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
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
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Tombol Kirim Materi
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowPrimary,
                              blurRadius: 16,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _handleSave,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Kirim Materi',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}