class JadwalMuridItem {
  final int id;
  final String mataPelajaran;
  final String topik;
  final String namaGuru;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String catatanPersiapan;
  final bool isSelesai;

  const JadwalMuridItem({
    required this.id,
    required this.mataPelajaran,
    required this.topik,
    required this.namaGuru,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    this.catatanPersiapan = '',
    this.isSelesai = false,
  });

  factory JadwalMuridItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId =
        rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return JadwalMuridItem(
      id: parsedId,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      topik: (json['topik'] ?? '-') as String,
      namaGuru: 'Kak ${(json['nama_guru'] ?? 'Pengajar')}',
      hari: (json['hari'] ?? '-') as String,
      jamMulai: (json['jam_mulai'] ?? '-') as String,
      jamSelesai: (json['jam_selesai'] ?? '-') as String,
      catatanPersiapan: (json['catatan_persiapan'] ?? '') as String,
      isSelesai: json['status'] == 'selesai',
    );
  }
}