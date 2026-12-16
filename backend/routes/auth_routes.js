const express = require('express');
const bcrypt = require('bcryptjs');
const db = require('../db');

const router = express.Router();

// Helper: rapikan format user sebelum dikirim ke Flutter (tanpa password_hash)
function formatUser(row) {
  const tgl = row.tanggal_lahir instanceof Date
    ? row.tanggal_lahir.toISOString().split('T')[0]
    : String(row.tanggal_lahir).split('T')[0];

  return {
    id: row.id,
    nama: row.nama,
    jenis_kelamin: row.jenis_kelamin,
    tanggal_lahir: tgl,
    nomor_hp: row.nomor_hp,
    alamat: row.alamat,
    email: row.email,
    role: row.role,
    jenjang: row.jenjang,
    bidang_mengajar: row.bidang_mengajar,
    avatar_color_index: row.avatar_color_index,
  };
}

// Helper: cek password (mendukung bcrypt & seed data awal)
async function verifyPassword(plainPassword, storedHash) {
  if (storedHash.startsWith('$2a$') || storedHash.startsWith('$2b$')) {
    return bcrypt.compare(plainPassword, storedHash);
  }
  return plainPassword === storedHash;
}

// 1. REGISTER AKUN BARU (MURID / GURU)
// POST /api/auth/register
router.post('/register', async (req, res) => {
  try {
    const {
      nama,
      jenis_kelamin,
      tanggal_lahir,
      nomor_hp,
      alamat,
      email,
      password,
      role,
      jenjang,
      bidang_mengajar,
    } = req.body;

    if (!nama || !email || !password || !role) {
      return res.status(400).json({
        success: false,
        message: 'Nama, email, kata sandi, dan peran wajib diisi.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    // Cek apakah email sudah terdaftar
    const [existing] = await db.query(
      'SELECT id FROM users WHERE email = ?',
      [normalizedEmail]
    );
    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar. Gunakan email lain.',
      });
    }

    // Enkripsi kata sandi
    const passwordHash = await bcrypt.hash(password, 10);

    const [result] = await db.query(
      `INSERT INTO users
        (nama, jenis_kelamin, tanggal_lahir, nomor_hp, alamat, email, password_hash, role, jenjang, bidang_mengajar)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        nama.trim(),
        jenis_kelamin || 'Laki-laki',
        tanggal_lahir || '2008-01-01',
        nomor_hp || '-',
        alamat || '-',
        normalizedEmail,
        passwordHash,
        role,
        role === 'murid' ? (jenjang || 'SMA') : null,
        role === 'guru' ? (bidang_mengajar || 'Matematika') : null,
      ]
    );

    const [rows] = await db.query('SELECT * FROM users WHERE id = ?', [
      result.insertId,
    ]);

    return res.status(201).json({
      success: true,
      message: 'Registrasi berhasil!',
      user: formatUser(rows[0]),
    });
  } catch (error) {
    console.error('Register error:', error);
    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server saat mendaftar.',
    });
  }
});

// 2. LOGIN
// POST /api/auth/login
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan kata sandi wajib diisi.',
      });
    }

    const [rows] = await db.query(
      'SELECT * FROM users WHERE email = ? LIMIT 1',
      [email.trim().toLowerCase()]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi salah.',
      });
    }

    const userRow = rows[0];
    const isMatch = await verifyPassword(password, userRow.password_hash);

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi salah.',
      });
    }

    return res.json({
      success: true,
      message: 'Login berhasil!',
      user: formatUser(userRow),
    });
  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server saat login.',
    });
  }
});

// 3. UPDATE BIODATA PROFIL
// PUT /api/auth/profile/:id
router.put('/profile/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const {
      nama,
      jenis_kelamin,
      tanggal_lahir,
      nomor_hp,
      alamat,
      jenjang,
      bidang_mengajar,
      avatar_color_index,
    } = req.body;

    await db.query(
      `UPDATE users
       SET nama = ?, jenis_kelamin = ?, tanggal_lahir = ?, nomor_hp = ?,
           alamat = ?, jenjang = ?, bidang_mengajar = ?, avatar_color_index = ?
       WHERE id = ?`,
      [
        nama,
        jenis_kelamin,
        tanggal_lahir,
        nomor_hp,
        alamat,
        jenjang || null,
        bidang_mengajar || null,
        avatar_color_index ?? 0,
        id,
      ]
    );

    const [rows] = await db.query('SELECT * FROM users WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Akun tidak ditemukan.',
      });
    }

    return res.json({
      success: true,
      message: 'Biodata berhasil diperbarui!',
      user: formatUser(rows[0]),
    });
  } catch (error) {
    console.error('Update profile error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui biodata.',
    });
  }
});

// 4. UBAH KATA SANDI
// PUT /api/auth/password/:id
router.put('/password/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { current_password, new_password } = req.body;

    if (!current_password || !new_password || new_password.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Kata sandi baru minimal 8 karakter.',
      });
    }

    const [rows] = await db.query('SELECT * FROM users WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Akun tidak ditemukan.',
      });
    }

    const isMatch = await verifyPassword(current_password, rows[0].password_hash);
    if (!isMatch) {
      return res.status(400).json({
        success: false,
        message: 'Kata sandi saat ini tidak sesuai.',
      });
    }

    const newHash = await bcrypt.hash(new_password, 10);
    await db.query('UPDATE users SET password_hash = ? WHERE id = ?', [
      newHash,
      id,
    ]);

    return res.json({
      success: true,
      message: 'Kata sandi berhasil diperbarui!',
    });
  } catch (error) {
    console.error('Update password error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui kata sandi.',
    });
  }
});

module.exports = router;