class JadwalDateHelper {
  static const Map<String, int> _petaHari = {
    'senin': DateTime.monday,
    'sen': DateTime.monday,
    'selasa': DateTime.tuesday,
    'sel': DateTime.tuesday,
    'rabu': DateTime.wednesday,
    'rab': DateTime.wednesday,
    'kamis': DateTime.thursday,
    'kam': DateTime.thursday,
    'jumat': DateTime.friday,
    "jum'at": DateTime.friday,
    'jum': DateTime.friday,
    'sabtu': DateTime.saturday,
    'sab': DateTime.saturday,
    'minggu': DateTime.sunday,
    'min': DateTime.sunday,
  };

  static const List<String> _namaBulan = [
    '',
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

  /// Mengambil tanggal terdekat (hari ini atau hari mendatang dalam 7 hari)
  /// berdasarkan nama hari seperti "Senin", "Selasa", dst.
  static DateTime hitungTanggalTerdekat(String namaHari) {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);

    final teksBersih = namaHari.trim().toLowerCase();
    if (teksBersih.isEmpty) return hariIni;

    // Ambil kata pertama jika formatnya misal "Senin, 12 Mei"
    final kataPertama = teksBersih.split(RegExp(r'[\s,]+')).first;
    final targetWeekday = _petaHari[kataPertama];

    if (targetWeekday == null) return hariIni;

    int selisih = targetWeekday - hariIni.weekday;
    if (selisih < 0) {
      selisih += 7;
    }

    return hariIni.add(Duration(days: selisih));
  }

  /// Singkatan hari 3 huruf kapital: "Senin" -> "SEN"
  static String singkatanHari(String namaHari) {
    final bersih = namaHari.trim();
    if (bersih.isEmpty) return '-';
    final kataPertama = bersih.split(RegExp(r'[\s,]+')).first;
    return kataPertama.length >= 3
        ? kataPertama.substring(0, 3).toUpperCase()
        : kataPertama.toUpperCase();
  }

  /// Angka tanggal sinkron dengan kalender: misal "14"
  static String angkaTanggal(String namaHari) {
    return hitungTanggalTerdekat(namaHari).day.toString();
  }

  /// Format tanggal lengkap Indonesia: misal "14 Desember 2026"
  static String formatTanggalLengkap(String namaHari) {
    final tgl = hitungTanggalTerdekat(namaHari);
    return '${tgl.day} ${_namaBulan[tgl.month]} ${tgl.year}';
  }

  /// Merapikan judul kartu agar tidak muncul "IPA • -" saat topik kosong
  static String formatJudulMapel(String mapel, String? topik) {
    final t = (topik ?? '').trim();
    if (t.isEmpty || t == '-') {
      return mapel.trim();
    }
    return '${mapel.trim()} • $t';
  }
}