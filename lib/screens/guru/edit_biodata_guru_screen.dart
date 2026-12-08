import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/dummy_auth.dart';
import 'profil_guru_screen.dart';

class EditProfilGuruScreen extends StatefulWidget {
  final RegisteredUser user;

  const EditProfilGuruScreen({super.key, required this.user});

  @override
  State<EditProfilGuruScreen> createState() => _EditProfilGuruScreenState();
}

class _EditProfilGuruScreenState extends State<EditProfilGuruScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _nomorHpController;
  late final TextEditingController _alamatController;
  late final TextEditingController _tanggalLahirController;
  final TextEditingController _mapelBaruController = TextEditingController();

  late DateTime _selectedTanggalLahir;
  late String _jenisKelamin;
  late int _selectedAvatarIndex;
  late List<String> _selectedMapel;

  final List<String> _opsiMapelDefault = [
    'Matematika',
    'Fisika',
    'Kimia',
    'Biologi',
    'Bahasa Inggris',
    'Bahasa Indonesia',
    'IPA',
    'IPS',
    'Ekonomi',
    'Informatika',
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

  @override
  void initState() {
    super.initState();
    _selectedTanggalLahir = widget.user.tanggalLahir;
    _namaController = TextEditingController(text: widget.user.nama);
    _emailController = TextEditingController(text: widget.user.email);
    _nomorHpController = TextEditingController(text: widget.user.nomorHp);
    _alamatController = TextEditingController(text: widget.user.alamat);
    _tanggalLahirController = TextEditingController(
      text: _formatTanggal(_selectedTanggalLahir),
    );
    _jenisKelamin = widget.user.jenisKelamin.isNotEmpty
        ? widget.user.jenisKelamin
        : 'Laki-laki';
    _selectedAvatarIndex = widget.user.avatarColorIndex %
        ProfilGuruScreen.avatarPalette.length;
    _selectedMapel = List<String>.from(widget.user.listBidangMengajar);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _nomorHpController.dispose();
    _alamatController.dispose();
    _tanggalLahirController.dispose();
    _mapelBaruController.dispose();
    super.dispose();
  }

  String get _previewInisial {
    final parts = _namaController.text
        .trim()
        .split(' ')
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  List<String> get _semuaOpsiMapel {
    return <String>{
      ..._opsiMapelDefault,
      ..._selectedMapel,
    }.toList();
  }

  Future<void> _pickTanggalLahir() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedTanggalLahir,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.card,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTanggalLahir = picked;
        _tanggalLahirController.text = _formatTanggal(picked);
      });
    }
  }

  void _toggleMapel(String mapel) {
    setState(() {
      if (_selectedMapel.contains(mapel)) {
        if (_selectedMapel.length == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Minimal pilih 1 mata pelajaran mengajar.'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        _selectedMapel.remove(mapel);
      } else {
        _selectedMapel.add(mapel);
      }
    });
  }

  void _tambahMapelKustom() {
    final teks = _mapelBaruController.text.trim();
    if (teks.isEmpty) return;

    final sudahAda = _selectedMapel.any(
      (m) => m.toLowerCase() == teks.toLowerCase(),
    );
    if (!sudahAda) {
      setState(() {
        _selectedMapel.add(teks);
      });
    }
    _mapelBaruController.clear();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMapel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal pilih 1 mata pelajaran mengajar.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final updated = widget.user.copyWith(
      nama: _namaController.text.trim(),
      nomorHp: _nomorHpController.text.trim(),
      alamat: _alamatController.text.trim(),
      tanggalLahir: _selectedTanggalLahir,
      jenisKelamin: _jenisKelamin,
      bidangMengajar: _selectedMapel.join(', '),
      avatarColorIndex: _selectedAvatarIndex,
    );

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = ProfilGuruScreen.avatarPalette[_selectedAvatarIndex];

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
                    'Edit Biodata',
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
                      // Kartu 1: Preview Avatar & Pilihan Warna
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
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: activeColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.accent,
                                  width: 3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _previewInisial,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _namaController.text.trim().isEmpty
                                  ? 'Nama Pengajar'
                                  : _namaController.text.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.user.email,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                ProfilGuruScreen.avatarPalette.length,
                                (index) {
                                  final color =
                                      ProfilGuruScreen.avatarPalette[index];
                                  final isSelected =
                                      _selectedAvatarIndex == index;
                                  return GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedAvatarIndex = index,
                                    ),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      width: 34,
                                      height: 34,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                        border: isSelected
                                            ? Border.all(
                                                color: AppColors.accent,
                                                width: 3,
                                              )
                                            : null,
                                      ),
                                      child: isSelected
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Kartu 2: Biodata Pengajar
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
                                    color: AppColors.softSurface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Pengajar',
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

                            _buildLabel('Nama Lengkap'),
                            _buildTextField(
                              controller: _namaController,
                              hint: 'Masukkan nama lengkap...',
                              prefixIcon: Icons.person_outline_rounded,
                              onChanged: (_) => setState(() {}),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nama lengkap wajib diisi'
                                  : null,
                            ),

                            const SizedBox(height: 14),

                            _buildLabel('Email Akun'),
                            TextFormField(
                              controller: _emailController,
                              readOnly: true,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF1F5F9),
                                prefixIcon: const Icon(
                                  Icons.mail_outline_rounded,
                                  size: 19,
                                  color: AppColors.textMuted,
                                ),
                                suffixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 17,
                                  color: AppColors.textMuted,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            _buildLabel('Nomor HP / WhatsApp'),
                            _buildTextField(
                              controller: _nomorHpController,
                              hint: 'Contoh: 0812-3456-7890',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Nomor HP wajib diisi'
                                  : null,
                            ),

                            const SizedBox(height: 14),

                            _buildLabel('Tanggal Lahir'),
                            TextFormField(
                              controller: _tanggalLahirController,
                              readOnly: true,
                              onTap: _pickTanggalLahir,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Pilih tanggal lahir...',
                                hintStyle: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                                filled: true,
                                fillColor: AppColors.inputFill,
                                prefixIcon: const Icon(
                                  Icons.cake_outlined,
                                  size: 19,
                                  color: AppColors.primary,
                                ),
                                suffixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            _buildLabel('Jenis Kelamin'),
                            Row(
                              children: ['Laki-laki', 'Perempuan'].map((opsi) {
                                final isSelected = _jenisKelamin == opsi;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: opsi == 'Laki-laki' ? 10 : 0,
                                    ),
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _jenisKelamin = opsi),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 150),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.inputFill,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          opsi,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 14),

                            _buildLabel('Alamat'),
                            _buildTextField(
                              controller: _alamatController,
                              hint: 'Masukkan alamat lengkap...',
                              prefixIcon: Icons.location_on_outlined,
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Kartu 3: Pilihan Bidang Mengajar + Tambah Mapel Kustom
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
                                  'Bidang Mengajar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${_selectedMapel.length} Dipilih',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Mapel yang dipilih otomatis muncul di Tambah Jadwal, Materi, & Tugas',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _semuaOpsiMapel.map((mapel) {
                                final isSelected =
                                    _selectedMapel.contains(mapel);
                                return GestureDetector(
                                  onTap: () => _toggleMapel(mapel),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.softSurface,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      mapel,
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
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _mapelBaruController,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _tambahMapelKustom(),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Tambah mapel lain...',
                                      hintStyle: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.inputFill,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: _tambahMapelKustom,
                                  child: Container(
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.add_rounded,
                                          size: 18,
                                          color: AppColors.textPrimary,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Tambah',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Tombol Simpan Perubahan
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
                          onPressed: _handleSave,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text(
                            'Simpan Perubahan',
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    int maxLines = 1,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textMuted,
        ),
        filled: true,
        fillColor: AppColors.inputFill,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 19, color: AppColors.primary)
            : null,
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
    );
  }
}