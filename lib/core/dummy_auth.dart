import '../services/api_service.dart';

enum UserRole { murid, guru }

class RegisteredUser {
  final int id;
  final String nama;
  final String jenisKelamin;
  final DateTime tanggalLahir;
  final String nomorHp;
  final String alamat;
  final String email;
  final String password;
  final UserRole role;
  final String? jenjang;
  final String? bidangMengajar;
  final int avatarColorIndex;

  const RegisteredUser({
    this.id = 0,
    required this.nama,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.nomorHp,
    required this.alamat,
    required this.email,
    this.password = '',
    required this.role,
    this.jenjang,
    this.bidangMengajar,
    this.avatarColorIndex = 0,
  });

  List<String> get listBidangMengajar {
    if (bidangMengajar == null || bidangMengajar!.trim().isEmpty) {
      return ['Matematika'];
    }
    return bidangMengajar!
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String get ringkasanBidangMengajar {
    final list = listBidangMengajar;
    if (list.length <= 1) return list.first;
    return '${list.first} +${list.length - 1} Mapel';
  }

  factory RegisteredUser.fromJson(JsonMap json) {
    return RegisteredUser(
      id: json['id'] as int,
      nama: json['nama'] as String,
      jenisKelamin: json['jenis_kelamin'] as String,
      tanggalLahir:
          DateTime.tryParse(json['tanggal_lahir'] as String) ?? DateTime(2008),
      nomorHp: json['nomor_hp'] as String,
      alamat: json['alamat'] as String,
      email: json['email'] as String,
      role: json['role'] == 'guru' ? UserRole.guru : UserRole.murid,
      jenjang: json['jenjang'] as String?,
      bidangMengajar: json['bidang_mengajar'] as String?,
      avatarColorIndex: (json['avatar_color_index'] as int?) ?? 0,
    );
  }

  RegisteredUser copyWith({
    int? id,
    String? nama,
    String? jenisKelamin,
    DateTime? tanggalLahir,
    String? nomorHp,
    String? alamat,
    String? password,
    String? jenjang,
    String? bidangMengajar,
    int? avatarColorIndex,
  }) {
    return RegisteredUser(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      nomorHp: nomorHp ?? this.nomorHp,
      alamat: alamat ?? this.alamat,
      email: email,
      password: password ?? this.password,
      role: role,
      jenjang: jenjang ?? this.jenjang,
      bidangMengajar: bidangMengajar ?? this.bidangMengajar,
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    );
  }
}

class DummyAuth {
  static const List<String> daftarBidangMengajar = [
    'Matematika',
    'Bahasa Indonesia',
    'Bahasa Inggris',
    'Ilmu Pengetahuan Alam (IPA)',
    'Ilmu Pengetahuan Sosial (IPS)',
    'Sejarah',
    'Pendidikan Pancasila (PPKn)',
    'Pendidikan Agama Islam (PAI)',
    'Mengaji / Iqro & Al-Qur\'an',
    'Tahfidz Al-Qur\'an',
    'Bahasa Arab',
    'Fiqih & Akidah Akhlak',
  ];

  static String _formatDateSql(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<RegisteredUser> register(RegisteredUser user) async {
    final res = await ApiService.register({
      'nama': user.nama,
      'jenis_kelamin': user.jenisKelamin,
      'tanggal_lahir': _formatDateSql(user.tanggalLahir),
      'nomor_hp': user.nomorHp,
      'alamat': user.alamat,
      'email': user.email,
      'password': user.password,
      'role': user.role == UserRole.guru ? 'guru' : 'murid',
      'jenjang': user.jenjang,
      'bidang_mengajar': user.bidangMengajar,
    });
    return RegisteredUser.fromJson(res['user'] as JsonMap);
  }

  static Future<RegisteredUser> login(String email, String password) async {
    final res = await ApiService.login(email: email, password: password);
    return RegisteredUser.fromJson(res['user'] as JsonMap);
  }

  static Future<RegisteredUser> updateUser(RegisteredUser updated) async {
    final res = await ApiService.updateProfile(updated.id, {
      'nama': updated.nama,
      'jenis_kelamin': updated.jenisKelamin,
      'tanggal_lahir': _formatDateSql(updated.tanggalLahir),
      'nomor_hp': updated.nomorHp,
      'alamat': updated.alamat,
      'jenjang': updated.jenjang,
      'bidang_mengajar': updated.bidangMengajar,
      'avatar_color_index': updated.avatarColorIndex,
    });
    return RegisteredUser.fromJson(res['user'] as JsonMap);
  }

  static Future<void> updatePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    await ApiService.updatePassword(
      userId: userId,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}