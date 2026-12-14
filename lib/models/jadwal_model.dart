import '../core/jadwal_date_helper.dart';

class JadwalMuridItem {
  final String id;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String mataPelajaran;
  final String topik;
  final String namaGuru;
  final String status;
  final String catatanPersiapan;

  const JadwalMuridItem({
    required this.id,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.mataPelajaran,
    this.topik = '',
    required this.namaGuru,
    this.status = 'Terjadwal',
    this.catatanPersiapan = '',
  });

  factory JadwalMuridItem.fromJson(Map<String, dynamic> json) {
    String rawJamMulai = (json['jam_mulai'] ?? json['jamMulai'] ?? '')
        .toString()
        .trim();
    String rawJamSelesai = (json['jam_selesai'] ?? json['jamSelesai'] ?? '')
        .toString()
        .trim();

    // Fallback jika backend mengirim gabungan "12:30 - 14:00 WIB" di kolom jam/waktu
    if (rawJamMulai.isEmpty) {
      final gabungan = (json['jam'] ?? json['waktu'] ?? '').toString().trim();
      if (gabungan.contains('-')) {
        final bagian = gabungan.split('-');
        rawJamMulai = bagian.first.trim();
        if (bagian.length > 1) {
          rawJamSelesai = bagian[1]
              .replaceAll(RegExp(r'WIB|WITA|WIT', caseSensitive: false), '')
              .trim();
        }
      } else {
        rawJamMulai = gabungan;
      }
    }

    return JadwalMuridItem(
      id: (json['id'] ?? '').toString(),
      hari: (json['hari'] ?? '').toString(),
      jamMulai: _formatJamRingkas(rawJamMulai),
      jamSelesai: _formatJamRingkas(rawJamSelesai),
      mataPelajaran:
          (json['mata_pelajaran'] ??
                  json['mataPelajaran'] ??
                  json['mapel'] ??
                  '')
              .toString(),
      topik: (json['topik'] ?? json['materi'] ?? '').toString(),
      namaGuru:
          (json['nama_guru'] ?? json['namaGuru'] ?? json['guru'] ?? 'Guru')
              .toString(),
      status: (json['status'] ?? 'Terjadwal').toString(),
      catatanPersiapan:
          (json['catatan_persiapan'] ??
                  json['catatanPersiapan'] ??
                  json['catatan'] ??
                  '')
              .toString(),
    );
  }

  static String _formatJamRingkas(String jam) {
    final bersih = jam.trim();
    // Jika dari MySQL berupa "12:30:00", ringkas menjadi "12:30"
    if (RegExp(r'^\d{2}:\d{2}:\d{2}$').hasMatch(bersih)) {
      return bersih.substring(0, 5);
    }
    return bersih;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hari': hari,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'mata_pelajaran': mataPelajaran,
      'topik': topik,
      'nama_guru': namaGuru,
      'status': status,
      'catatan_persiapan': catatanPersiapan,
    };
  }

  /// Alias kompatibilitas untuk widget JadwalMuridCard
  String get mapel => mataPelajaran;
  String get guru => namaGuru;
  String get jam =>
      jamSelesai.isNotEmpty ? '$jamMulai - $jamSelesai WIB' : jamMulai;

  /// Tanggal kalender terdekat berdasarkan nama hari jadwal
  DateTime get tanggalTerdekat => JadwalDateHelper.hitungTanggalTerdekat(hari);

  /// Contoh: "SEN"
  String get hariSingkat => JadwalDateHelper.singkatanHari(hari);

  /// Contoh: "14" (sinkron otomatis dengan tanggal kalender)
  String get tanggalSinkron => JadwalDateHelper.angkaTanggal(hari);

  /// Contoh: "14 Desember 2026"
  String get tanggalLengkap => JadwalDateHelper.formatTanggalLengkap(hari);

  /// Contoh: "IPA" (jika topik kosong/"-") atau "IPA • Gaya & Gerak"
  String get judulTampilan =>
      JadwalDateHelper.formatJudulMapel(mataPelajaran, topik);

  bool get isSelesai => status.trim().toLowerCase() == 'selesai';
}