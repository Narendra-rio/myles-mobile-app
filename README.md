# MyLes — Aplikasi Manajemen Bimbingan Belajar Privat Berbasis Mobile

Aplikasi manajemen bimbingan belajar privat satu lawan satu (*one-on-one*) berbasis *mobile* yang mengintegrasikan peran **Guru (Pengajar)** dan **Murid (Pelajar)** menggunakan **Flutter**, **Node.js (Express.js)**, dan **MySQL**.

## Identitas Pengembang
- **Nama:** Narendra Rio Novendi
- **NIM:** 24051214160
- **Kelas:** SI 2024 E
- **Program Studi:** Sistem Informasi, Fakultas Teknik, Universitas Negeri Surabaya (UNESA)
- **Mata Kuliah:** Pemrograman Aplikasi Bergerak (PAB)

## Struktur Repository
- **Root (`lib/`, `assets/`, `pubspec.yaml`, dll.):** Source code *Frontend* Flutter (Dart)
- **`backend/`:** Source code *Backend* REST API (Node.js & Express.js)
- **`database/`:** Script basis data MySQL (`mylesDB.sql`)

## Cara Menjalankan Proyek

### 1. Setup Database
1. Nyalakan MySQL (XAMPP/Laragon) dan buat database `myles_db` di phpMyAdmin.
2. Impor berkas `database/mylesDB.sql`.

### 2. Menjalankan Backend
```bash
cd backend
npm install
node server.js