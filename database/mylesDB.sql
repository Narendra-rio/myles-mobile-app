-- Matikan notifikasi "Note" bawaan dari IF EXISTS / IF NOT EXISTS
SET sql_notes = 0;

CREATE DATABASE IF NOT EXISTS myles_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE myles_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS assignments;
DROP TABLE IF EXISTS materials;
DROP TABLE IF EXISTS schedules;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Tabel Users (Murid & Guru)
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(120) NOT NULL,
  jenis_kelamin ENUM('Laki-laki', 'Perempuan') NOT NULL,
  tanggal_lahir DATE NOT NULL,
  nomor_hp VARCHAR(30) NOT NULL,
  alamat TEXT NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('murid', 'guru') NOT NULL,
  jenjang ENUM('SD', 'SMP', 'SMA', 'Umum') NULL,
  bidang_mengajar VARCHAR(255) NULL,
  avatar_color_index INT NOT NULL DEFAULT 0,
  foto_profil LONGTEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tabel Schedules (Jadwal Les 1-on-1)
CREATE TABLE schedules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  guru_id INT NOT NULL,
  murid_id INT NOT NULL,
  mata_pelajaran VARCHAR(100) NOT NULL,
  topik VARCHAR(150) NOT NULL,
  hari VARCHAR(50) NOT NULL,
  jam_mulai VARCHAR(10) NOT NULL,
  jam_selesai VARCHAR(10) NOT NULL,
  catatan_persiapan TEXT NULL,
  status ENUM('terjadwal', 'selesai') NOT NULL DEFAULT 'terjadwal',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_schedules_guru
    FOREIGN KEY (guru_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_schedules_murid
    FOREIGN KEY (murid_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. Tabel Materials (Materi Belajar 1-on-1)
CREATE TABLE materials (
  id INT AUTO_INCREMENT PRIMARY KEY,
  guru_id INT NOT NULL,
  murid_id INT NOT NULL,
  mata_pelajaran VARCHAR(100) NOT NULL,
  judul VARCHAR(160) NOT NULL,
  ringkasan TEXT NOT NULL,
  file_pdf_name VARCHAR(180) NULL,
  file_pdf_url VARCHAR(255) NULL,
  tautan_video VARCHAR(255) NULL,
  tanggal_label VARCHAR(40) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_materials_guru
    FOREIGN KEY (guru_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_materials_murid
    FOREIGN KEY (murid_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 4. Tabel Assignments (Tugas, Jawaban & Penilaian 1-on-1)
CREATE TABLE assignments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  guru_id INT NOT NULL,
  murid_id INT NOT NULL,
  mata_pelajaran VARCHAR(100) NOT NULL,
  judul VARCHAR(160) NOT NULL,
  instruksi TEXT NOT NULL,
  tenggat VARCHAR(60) NOT NULL,
  file_soal_name VARCHAR(180) NULL,
  file_soal_url VARCHAR(255) NULL,
  status ENUM('menunggu', 'perlu_dinilai', 'selesai') NOT NULL DEFAULT 'menunggu',
  catatan_murid TEXT NULL,
  file_jawaban_name VARCHAR(180) NULL,
  file_jawaban_url VARCHAR(255) NULL,
  ukuran_jawaban VARCHAR(30) NULL,
  waktu_dikumpulkan VARCHAR(50) NULL,
  tanggal_dinilai VARCHAR(40) NULL,
  nilai INT NULL,
  catatan_guru TEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_assignments_guru
    FOREIGN KEY (guru_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_assignments_murid
    FOREIGN KEY (murid_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. Data Awal Users (1 Guru + 10 Murid)
-- Password semua akun: password123
INSERT INTO users
  (nama, jenis_kelamin, tanggal_lahir, nomor_hp, alamat, email, password_hash, role, jenjang, bidang_mengajar, avatar_color_index)
VALUES
  -- ID 1: Guru
  ('Dimas Saputra', 'Laki-laki', '1998-08-12', '0812-9876-5432', 'Jl. Anggrek No. 5, Jakarta', 'guru@myles.com', 'password123', 'guru', NULL, 'Matematika, Fisika, IPA', 0),

  -- ID 2 - 11: 10 Murid
  ('Alya Putri Ramadhani', 'Perempuan', '2009-05-14', '0812-3456-7890', 'Jl. Melati No. 14, Menteng, Jakarta Pusat', 'murid@myles.com', 'password123', 'murid', 'SMA', NULL, 0),
  ('Rafi Pratama', 'Laki-laki', '2012-08-22', '0857-8890-1122', 'Jl. Kenanga No. 8, Kebayoran Baru, Jakarta Selatan', 'rafi.pratama@email.com', 'password123', 'murid', 'SMP', NULL, 1),
  ('Nadia Salsabila', 'Perempuan', '2009-11-03', '0813-5544-3322', 'Jl. Dahlia No. 21, Tebet, Jakarta Selatan', 'nadia.salsabila@email.com', 'password123', 'murid', 'SMA', NULL, 2),
  ('Dimas Pratama', 'Laki-laki', '2015-02-19', '0821-7766-9900', 'Jl. Flamboyan No. 5, Kemang, Jakarta Selatan', 'dimas.pratama@email.com', 'password123', 'murid', 'SD', NULL, 3),
  ('Keisha Azzahra', 'Perempuan', '2012-07-11', '0812-4411-2205', 'Jl. Cempaka Putih Tengah No. 18, Jakarta Pusat', 'keisha.azzahra@email.com', 'password123', 'murid', 'SMP', NULL, 4),
  ('Bima Sakti Nugroho', 'Laki-laki', '2008-02-28', '0856-9910-3306', 'Jl. Kelapa Gading Boulevard No. 42, Jakarta Utara', 'bima.sakti@email.com', 'password123', 'murid', 'SMA', NULL, 5),
  ('Zahra Aulia Putri', 'Perempuan', '2015-09-09', '0822-3109-4407', 'Jl. Bintaro Jaya Sektor 5 No. 9, Tangerang Selatan', 'zahra.aulia@email.com', 'password123', 'murid', 'SD', NULL, 0),
  ('Farhan Maulana', 'Laki-laki', '2005-04-17', '0819-7723-5508', 'Jl. Margonda Raya No. 102, Depok', 'farhan.maulana@email.com', 'password123', 'murid', 'Umum', NULL, 1),
  ('Cintya Maharani', 'Perempuan', '2011-10-30', '0858-6612-6609', 'Jl. Kalimalang Raya No. 27, Jakarta Timur', 'cintya.maharani@email.com', 'password123', 'murid', 'SMP', NULL, 2),
  ('Gilang Ramadhan', 'Laki-laki', '2008-12-05', '0813-8004-7710', 'Jl. Puri Indah Raya Blok C-4, Jakarta Barat', 'gilang.ramadhan@email.com', 'password123', 'murid', 'SMA', NULL, 3);

-- 6. Data Jadwal Les
INSERT INTO schedules
  (guru_id, murid_id, mata_pelajaran, topik, hari, jam_mulai, jam_selesai, catatan_persiapan, status)
VALUES
  (1, 2, 'Matematika', 'Kalkulus Dasar & Limit', 'Senin, 7 Des', '16:00', '17:30', 'Bawa buku latihan bab 3 dan kalkulator ilmiah ya.', 'terjadwal'),
  (1, 2, 'Fisika', 'Hukum Newton & Dinamika Gerak', 'Rabu, 9 Des', '16:00', '17:30', 'Siapkan ringkasan rumus gaya gesek.', 'terjadwal'),
  (1, 3, 'Matematika', 'Sistem Persamaan Linear', 'Senin, 7 Des', '18:30', '20:00', 'Review materi SPLDV metode substitusi.', 'terjadwal'),
  (1, 4, 'Matematika', 'Identitas Trigonometri', 'Selasa, 8 Des', '15:30', '17:00', 'Hafalkan tabel sudut istimewa sebelum sesi.', 'terjadwal'),
  (1, 5, 'Matematika', 'Operasi Pecahan Campuran', 'Selasa, 8 Des', '14:00', '15:00', 'Siapkan buku kotak-kotak dan pensil warna.', 'terjadwal'),
  (1, 6, 'IPA', 'Getaran, Gelombang & Bunyi', 'Kamis, 10 Des', '16:00', '17:30', 'Baca halaman 45-52 di buku paket IPA.', 'terjadwal'),
  (1, 7, 'Fisika', 'Listrik Dinamis & Rangkaian', 'Jumat, 11 Des', '15:30', '17:00', 'Bawa lembar latihan soal seri-paralel.', 'selesai'),
  (1, 9, 'Matematika', 'Penalaran Kuantitatif UTBK', 'Sabtu, 12 Des', '09:00', '10:30', 'Kerjakan paket tryout 1 sebelum sesi dimulai.', 'terjadwal');

-- 7. Data Materi Belajar
INSERT INTO materials
  (guru_id, murid_id, mata_pelajaran, judul, ringkasan, file_pdf_name, tautan_video, tanggal_label)
VALUES
  (1, 2, 'Matematika', 'Modul Integral Tak Tentu & Contoh Soal', 'Ringkasan konsep integral substitusi, integral parsial, serta 15 variasi latihan soal lengkap dengan pembahasan.', 'Modul_Integral_TakTentu.pdf', 'https://youtube.com/watch?v=myles-integral', '5 Des 2026'),
  (1, 2, 'Fisika', 'Hukum Newton & Dinamika Gerak', 'Memahami konsep gaya, percepatan, tegangan tali, dan gaya gesek melalui ilustrasi kasus sehari-hari.', 'Modul_Dinamika_Gerak.pdf', 'https://youtube.com/watch?v=myles-newton', '3 Des 2026'),
  (1, 4, 'Matematika', 'Rangkuman Rumus Cepat Trigonometri', 'Kumpulan rumus identitas, sudut rangkap, dan trik pengerjaan soal ujian mandiri.', 'Rumus_Cepat_Trigonometri.pdf', 'https://youtube.com/watch?v=myles-trigo', '2 Des 2026'),
  (1, 3, 'Matematika', 'Aljabar Dasar & Sistem Persamaan Linear', 'Konsep SPLDV dengan metode eliminasi, substitusi, dan grafik beserta soal cerita terapan.', 'Modul_SPLDV_SMP.pdf', NULL, '1 Des 2026'),
  (1, 6, 'IPA', 'Ringkasan Gelombang Transversal & Longitudinal', 'Perbedaan jenis gelombang, rumus cepat rambat, dan latihan soal frekuensi periode.', 'Modul_Gelombang_SMP.pdf', 'https://youtube.com/watch?v=myles-gelombang', '4 Des 2026'),
  (1, 9, 'Matematika', 'Strategi Cepat Penalaran Kuantitatif', 'Trik perbandingan kuantitatif, aritmetika sosial, dan pola bilangan untuk persiapan tes.', 'Modul_Kuantitatif_Umum.pdf', NULL, '5 Des 2026');

-- 8. Data Tugas & Penilaian
INSERT INTO assignments
  (guru_id, murid_id, mata_pelajaran, judul, instruksi, tenggat, file_soal_name, status, catatan_murid, file_jawaban_name, ukuran_jawaban, waktu_dikumpulkan, tanggal_dinilai, nilai, catatan_guru)
VALUES
  -- Tugas Alya (ID 2): lengkap 3 status (menunggu, perlu_dinilai, selesai)
  (1, 2, 'Fisika', 'Analisis Soal Hukum Newton II', 'Hitung percepatan dan gaya gesek pada 3 studi kasus benda di bidang miring dengan diagram gaya lengkap.', '8 Des 2026, 23:59', 'Soal_Hukum_Newton.pdf', 'menunggu', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (1, 2, 'Matematika', 'Latihan Soal Limit Fungsi Aljabar', 'Kerjakan 5 soal esai pembuktian limit fungsi aljabar pada lampiran PDF.', '7 Des 2026, 23:59', 'Soal_Limit_Fungsi.pdf', 'perlu_dinilai', 'Kak Dimas, berikut jawaban 5 soal pembuktian limit dari Alya dalam format PDF ya.', 'Jawaban_Limit_AlyaPutri.pdf', '1.8 MB', '6 Des, 19:45 WIB', NULL, NULL, NULL),
  (1, 2, 'Matematika', 'Evaluasi Bab Turunan & Nilai Maksimum', 'Selesaikan 4 soal aplikasi turunan pada optimasi bangun ruang.', '2 Des 2026, 23:59', NULL, 'selesai', 'Berikut lembar jawaban evaluasi turunan dari Alya Kak.', 'Evaluasi_Turunan_Alya.pdf', '1.6 MB', '1 Des, 20:10 WIB', '2 Des 2026', 95, 'Langkah pembuktian sudah sangat runtut dan teliti.'),

  -- Tugas Rafi (ID 3)
  (1, 3, 'Matematika', 'Soal Cerita Sistem Persamaan Linear', 'Selesaikan 8 soal penerapan SPLDV menggunakan metode eliminasi dan substitusi.', '9 Des 2026, 23:59', 'Soal_Cerita_SPLDV.pdf', 'menunggu', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (1, 3, 'Matematika', 'Latihan Pemfaktoran Aljabar', 'Sederhanakan 10 bentuk aljabar kuadrat beserta langkahnya.', '30 Nov 2026, 23:59', NULL, 'selesai', 'Sudah Rafi kumpulkan ya Kak.', 'Aljabar_Rafi.pdf', '1.1 MB', '29 Nov, 17:30 WIB', '30 Nov 2026', 82, 'Sudah baik, perhatikan kembali tanda negatif saat pindah ruas.'),

  -- Tugas Nadia (ID 4)
  (1, 4, 'Matematika', 'Kuis Identitas Trigonometri Dasar', 'Buktikan 6 identitas trigonometri sudut rangkap beserta langkah penjabarannya.', '1 Des 2026, 23:59', NULL, 'selesai', 'Sudah Nadia kerjakan semua nomornya ya Kak Dimas.', 'Kuis_Trigo_Nadia.pdf', '1.4 MB', '30 Nov, 18:20 WIB', '1 Des 2026', 92, 'Pembuktian sangat rapi dan tepat di seluruh nomor.'),

  -- Tugas Keisha (ID 6)
  (1, 6, 'IPA', 'Latihan Perhitungan Frekuensi & Periode', 'Kerjakan 6 soal perhitungan gelombang pada lampiran PDF.', '10 Des 2026, 23:59', 'Soal_Gelombang_Keisha.pdf', 'perlu_dinilai', 'Ini jawaban Keisha Kak, nomor 6 agak ragu sedikit.', 'Jawaban_Gelombang_Keisha.pdf', '1.3 MB', '6 Des, 16:15 WIB', NULL, NULL, NULL),

  -- Tugas Bima (ID 7)
  (1, 7, 'Fisika', 'Evaluasi Rangkaian Hambatan Seri-Paralel', 'Hitung kuat arus total dan tegangan tiap resistor pada 4 rangkaian.', '3 Des 2026, 23:59', 'Soal_Listrik_Bima.pdf', 'selesai', 'Jawaban sudah lengkap dengan sketsa rangkaian Kak.', 'Evaluasi_Listrik_Bima.pdf', '2.1 MB', '2 Des, 21:05 WIB', '3 Des 2026', 88, 'Perhitungan hukum Ohm sudah sangat kuat.'),

  -- Tugas Farhan (ID 9)
  (1, 9, 'Matematika', 'Drill 15 Soal Penalaran Kuantitatif', 'Kerjakan paket latihan kuantitatif dengan target waktu maksimal 25 menit.', '11 Des 2026, 23:59', 'Drill_Kuantitatif_01.pdf', 'menunggu', NULL, NULL, NULL, NULL, NULL, NULL, NULL),

  -- Tugas Gilang (ID 11)
  (1, 11, 'Matematika', 'Kuis Matriks & Determinan 3x3', 'Tentukan determinan dan invers dari 5 matriks pada soal.', '4 Des 2026, 23:59', NULL, 'selesai', 'Selesai dikerjakan Kak Dimas.', 'Kuis_Matriks_Gilang.pdf', '1.5 MB', '3 Des, 19:00 WIB', '4 Des 2026', 78, 'Metode Sarrus sudah benar, perlu latihan lebih lanjut pada kofaktor.');

-- Aktifkan kembali notifikasi Note seperti semula
SET sql_notes = 1;