int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class MuridProfile {
  final int id;
  final String nama;
  final String jenjang; // SD, SMP, SMA, Umum
  final String email;
  final String nomorHp;
  final String alamat;
  final String tanggalLahir;
  final String jenisKelamin;
  final int avatarColorIndex;

  const MuridProfile({
    required this.id,
    required this.nama,
    required this.jenjang,
    required this.email,
    required this.nomorHp,
    required this.alamat,
    required this.tanggalLahir,
    required this.jenisKelamin,
    this.avatarColorIndex = 0,
  });

  factory MuridProfile.fromJson(Map<String, dynamic> json) {
    return MuridProfile(
      id: _parseInt(json['id']),
      nama: (json['nama'] ?? '-') as String,
      jenjang: (json['jenjang'] ?? 'SMA') as String,
      email: (json['email'] ?? '-') as String,
      nomorHp: (json['nomor_hp'] ?? '-') as String,
      alamat: (json['alamat'] ?? '-') as String,
      tanggalLahir: (json['tanggal_lahir'] ?? '-') as String,
      jenisKelamin: (json['jenis_kelamin'] ?? 'Laki-laki') as String,
      avatarColorIndex: _parseInt(json['avatar_color_index']),
    );
  }

  String get namaSingkat {
    final parts = nama.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.length <= 2) return nama;
    return '${parts[0]} ${parts[1]}';
  }

  String get namaDepan {
    final parts = nama.trim().split(' ').where((e) => e.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.first : nama;
  }

  String get inisial {
    final parts = nama.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String get jenjangLengkap {
    switch (jenjang) {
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
}

enum StatusJadwal { terjadwal, selesai }

class JadwalGuruItem {
  final int id;
  final MuridProfile murid;
  final String mataPelajaran;
  final String topik;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String catatanPersiapan;
  final StatusJadwal status;

  const JadwalGuruItem({
    this.id = 0,
    required this.murid,
    required this.mataPelajaran,
    required this.topik,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    this.catatanPersiapan = '',
    this.status = StatusJadwal.terjadwal,
  });

  factory JadwalGuruItem.fromJson(Map<String, dynamic> json) {
    final murid = MuridProfile(
      id: _parseInt(json['murid_id']),
      nama: (json['nama_murid'] ?? '-') as String,
      jenjang: (json['jenjang_murid'] ?? 'SMA') as String,
      email: (json['email_murid'] ?? '-') as String,
      nomorHp: (json['hp_murid'] ?? '-') as String,
      alamat: (json['alamat_murid'] ?? '-') as String,
      tanggalLahir: (json['lahir_murid'] ?? '-') as String,
      jenisKelamin: (json['gender_murid'] ?? 'Laki-laki') as String,
      avatarColorIndex: _parseInt(json['avatar_murid']),
    );

    return JadwalGuruItem(
      id: _parseInt(json['id']),
      murid: murid,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      topik: (json['topik'] ?? '-') as String,
      hari: (json['hari'] ?? '-') as String,
      jamMulai: (json['jam_mulai'] ?? '-') as String,
      jamSelesai: (json['jam_selesai'] ?? '-') as String,
      catatanPersiapan: (json['catatan_persiapan'] ?? '') as String,
      status: json['status'] == 'selesai'
          ? StatusJadwal.selesai
          : StatusJadwal.terjadwal,
    );
  }

  JadwalGuruItem copyWith({int? id, StatusJadwal? status}) {
    return JadwalGuruItem(
      id: id ?? this.id,
      murid: murid,
      mataPelajaran: mataPelajaran,
      topik: topik,
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      catatanPersiapan: catatanPersiapan,
      status: status ?? this.status,
    );
  }
}

class MateriGuruItem {
  final int id;
  final MuridProfile murid;
  final String mataPelajaran;
  final String judul;
  final String ringkasan;
  final String tanggal;
  final String? namaFilePdf;
  final String? tautanVideo;

  const MateriGuruItem({
    this.id = 0,
    required this.murid,
    required this.mataPelajaran,
    required this.judul,
    required this.ringkasan,
    required this.tanggal,
    this.namaFilePdf,
    this.tautanVideo,
  });

  factory MateriGuruItem.fromJson(Map<String, dynamic> json) {
    final murid = MuridProfile(
      id: _parseInt(json['murid_id']),
      nama: (json['nama_murid'] ?? '-') as String,
      jenjang: (json['jenjang_murid'] ?? 'SMA') as String,
      email: '-',
      nomorHp: '-',
      alamat: '-',
      tanggalLahir: '-',
      jenisKelamin: 'Laki-laki',
    );

    return MateriGuruItem(
      id: _parseInt(json['id']),
      murid: murid,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      judul: (json['judul'] ?? '-') as String,
      ringkasan: (json['ringkasan'] ?? '-') as String,
      tanggal: (json['tanggal_label'] ?? '-') as String,
      namaFilePdf: json['file_pdf_name'] as String?,
      tautanVideo: json['tautan_video'] as String?,
    );
  }
}

enum StatusTugasGuru { perluDinilai, menunggu, selesai }

class TugasGuruItem {
  final int id;
  final MuridProfile murid;
  final String mataPelajaran;
  final String judul;
  final String instruksi;
  final String tenggat;
  final StatusTugasGuru status;
  final String? namaFileSoal;
  final String? catatanMurid;
  final String? namaFileJawaban;
  final String? ukuranFileJawaban;
  final String? waktuDikumpulkan;
  final String? tanggalDinilai;
  final int? nilai;
  final String? catatanGuru;

  const TugasGuruItem({
    this.id = 0,
    required this.murid,
    required this.mataPelajaran,
    required this.judul,
    required this.instruksi,
    required this.tenggat,
    required this.status,
    this.namaFileSoal,
    this.catatanMurid,
    this.namaFileJawaban,
    this.ukuranFileJawaban,
    this.waktuDikumpulkan,
    this.tanggalDinilai,
    this.nilai,
    this.catatanGuru,
  });

  factory TugasGuruItem.fromJson(Map<String, dynamic> json) {
    final murid = MuridProfile(
      id: _parseInt(json['murid_id']),
      nama: (json['nama_murid'] ?? '-') as String,
      jenjang: (json['jenjang_murid'] ?? 'SMA') as String,
      email: '-',
      nomorHp: '-',
      alamat: '-',
      tanggalLahir: '-',
      jenisKelamin: 'Laki-laki',
    );

    StatusTugasGuru parsedStatus;
    switch (json['status']) {
      case 'perlu_dinilai':
        parsedStatus = StatusTugasGuru.perluDinilai;
        break;
      case 'selesai':
        parsedStatus = StatusTugasGuru.selesai;
        break;
      default:
        parsedStatus = StatusTugasGuru.menunggu;
    }

    return TugasGuruItem(
      id: _parseInt(json['id']),
      murid: murid,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      judul: (json['judul'] ?? '-') as String,
      instruksi: (json['instruksi'] ?? '-') as String,
      tenggat: (json['tenggat'] ?? '-') as String,
      status: parsedStatus,
      namaFileSoal: json['file_soal_name'] as String?,
      catatanMurid: json['catatan_murid'] as String?,
      namaFileJawaban: json['file_jawaban_name'] as String?,
      ukuranFileJawaban: json['ukuran_jawaban'] as String?,
      waktuDikumpulkan: json['waktu_dikumpulkan'] as String?,
      tanggalDinilai: json['tanggal_dinilai'] as String?,
      nilai: json['nilai'] != null ? _parseInt(json['nilai']) : null,
      catatanGuru: json['catatan_guru'] as String?,
    );
  }

  TugasGuruItem copyWith({
    int? id,
    StatusTugasGuru? status,
    String? tanggalDinilai,
    int? nilai,
    String? catatanGuru,
  }) {
    return TugasGuruItem(
      id: id ?? this.id,
      murid: murid,
      mataPelajaran: mataPelajaran,
      judul: judul,
      instruksi: instruksi,
      tenggat: tenggat,
      status: status ?? this.status,
      namaFileSoal: namaFileSoal,
      catatanMurid: catatanMurid,
      namaFileJawaban: namaFileJawaban,
      ukuranFileJawaban: ukuranFileJawaban,
      waktuDikumpulkan: waktuDikumpulkan,
      tanggalDinilai: tanggalDinilai ?? this.tanggalDinilai,
      nilai: nilai ?? this.nilai,
      catatanGuru: catatanGuru ?? this.catatanGuru,
    );
  }
}