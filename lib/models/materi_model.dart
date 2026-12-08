class MateriItem {
  final int id;
  final String mataPelajaran;
  final String judul;
  final String ringkasan;
  final String tanggal;
  final String namaGuru;
  final String? namaFilePdf;
  final String? tautanVideo;

  const MateriItem({
    required this.id,
    required this.mataPelajaran,
    required this.judul,
    required this.ringkasan,
    required this.tanggal,
    required this.namaGuru,
    this.namaFilePdf,
    this.tautanVideo,
  });

  factory MateriItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final parsedId =
        rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return MateriItem(
      id: parsedId,
      mataPelajaran: (json['mata_pelajaran'] ?? '-') as String,
      judul: (json['judul'] ?? '-') as String,
      ringkasan: (json['ringkasan'] ?? '-') as String,
      tanggal: (json['tanggal_label'] ?? '-') as String,
      namaGuru: 'Kak ${(json['nama_guru'] ?? 'Pengajar')}',
      namaFilePdf: json['file_pdf_name'] as String?,
      tautanVideo: json['tautan_video'] as String?,
    );
  }
}