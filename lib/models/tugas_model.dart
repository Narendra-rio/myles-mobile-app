enum StatusTugas { belumDikerjakan, menungguPenilaian, dinilai }

class TugasItem {
  final int id;
  final String mataPelajaran;
  final String judul;
  final String instruksi;
  final String tenggat;
  final StatusTugas status;
  final String namaGuru;
  final String? namaFileSoal;
  final String? catatanMurid;
  final String? namaFileJawaban;
  final String? waktuDikumpulkan;
  final int? nilai;
  final String? catatanGuru;
  final String? tanggalDinilai;

  const TugasItem({
    required this.id,
    required this.mataPelajaran,
    required this.judul,
    required this.instruksi,
    required this.tenggat,
    required this.status,
    required this.namaGuru,
    this.namaFileSoal,
    this.catatanMurid,
    this.namaFileJawaban,
    this.waktuDikumpulkan,
    this.nilai,
    this.catatanGuru,
    this.tanggalDinilai,
  });

  factory TugasItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId =
        rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    StatusTugas parsedStatus;
    switch (json['status']) {
      case 'perlu_dinilai':
        parsedStatus = StatusTugas.menungguPenilaian;
        break;
      case 'selesai':
        parsedStatus = StatusTugas.dinilai;
        break;
      default:
        parsedStatus = StatusTugas.belumDikerjakan;
    }

    final rawNilai = json['nilai'];
    final parsedNilai = rawNilai == null
        ? null
        : (rawNilai is int ? rawNilai : int.tryParse(rawNilai.toString()));

    return TugasItem(
      id: parsedId,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      judul: (json['judul'] ?? '-') as String,
      instruksi: (json['instruksi'] ?? '-') as String,
      tenggat: (json['tenggat'] ?? '-') as String,
      status: parsedStatus,
      namaGuru: 'Kak ${(json['nama_guru'] ?? 'Pengajar')}',
      namaFileSoal: json['file_soal_name'] as String?,
      catatanMurid: json['catatan_murid'] as String?,
      namaFileJawaban: json['file_jawaban_name'] as String?,
      waktuDikumpulkan: json['waktu_dikumpulkan'] as String?,
      nilai: parsedNilai,
      catatanGuru: json['catatan_guru'] as String?,
      tanggalDinilai: json['tanggal_dinilai'] as String?,
    );
  }

  TugasItem copyWith({
    StatusTugas? status,
    String? catatanMurid,
    String? namaFileJawaban,
    String? waktuDikumpulkan,
    int? nilai,
    String? catatanGuru,
    String? tanggalDinilai,
  }) {
    return TugasItem(
      id: id,
      mataPelajaran: mataPelajaran,
      judul: judul,
      instruksi: instruksi,
      tenggat: tenggat,
      status: status ?? this.status,
      namaGuru: namaGuru,
      namaFileSoal: namaFileSoal,
      catatanMurid: catatanMurid ?? this.catatanMurid,
      namaFileJawaban: namaFileJawaban ?? this.namaFileJawaban,
      waktuDikumpulkan: waktuDikumpulkan ?? this.waktuDikumpulkan,
      nilai: nilai ?? this.nilai,
      catatanGuru: catatanGuru ?? this.catatanGuru,
      tanggalDinilai: tanggalDinilai ?? this.tanggalDinilai,
    );
  }
}