const express = require('express');
const db = require('../db');

const router = express.Router();

function formatTanggalIndo(dateValue) {
  if (!dateValue) return '-';
  const bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  const d = dateValue instanceof Date ? dateValue : new Date(dateValue);
  if (Number.isNaN(d.getTime())) return String(dateValue);
  return `${d.getDate()} ${bulan[d.getMonth()]} ${d.getFullYear()}`;
}

// =====================================================
// 1. DATA MURID (GET /api/students)
// =====================================================
router.get('/students', async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT id, nama, jenjang, email, nomor_hp, alamat,
              tanggal_lahir, jenis_kelamin, avatar_color_index
       FROM users
       WHERE role = 'murid'
       ORDER BY id ASC`
    );

    const students = rows.map((row) => ({
      id: row.id,
      nama: row.nama,
      jenjang: row.jenjang || 'SMA',
      email: row.email,
      nomor_hp: row.nomor_hp,
      alamat: row.alamat,
      tanggal_lahir: formatTanggalIndo(row.tanggal_lahir),
      jenis_kelamin: row.jenis_kelamin,
      avatar_color_index: row.avatar_color_index,
    }));

    res.json({ success: true, data: students });
  } catch (error) {
    console.error('Get students error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengambil data murid.' });
  }
});

// =====================================================
// 2. JADWAL LES (SCHEDULES)
// =====================================================
// GET /api/schedules?role=guru&user_id=1  atau  ?role=murid&user_id=2
router.get('/schedules', async (req, res) => {
  try {
    const { role, user_id } = req.query;
    let sql = `
      SELECT s.*,
             g.nama AS nama_guru,
             m.nama AS nama_murid,
             m.jenjang AS jenjang_murid,
             m.email AS email_murid,
             m.nomor_hp AS hp_murid,
             m.alamat AS alamat_murid,
             m.tanggal_lahir AS lahir_murid,
             m.jenis_kelamin AS gender_murid,
             m.avatar_color_index AS avatar_murid
      FROM schedules s
      JOIN users g ON s.guru_id = g.id
      JOIN users m ON s.murid_id = m.id
    `;
    const params = [];

    if (role === 'guru' && user_id) {
      sql += ' WHERE s.guru_id = ?';
      params.push(user_id);
    } else if (role === 'murid' && user_id) {
      sql += ' WHERE s.murid_id = ?';
      params.push(user_id);
    }

    sql += ' ORDER BY s.id DESC';
    const [rows] = await db.query(sql, params);

    const formatted = rows.map((r) => ({
      ...r,
      lahir_murid: formatTanggalIndo(r.lahir_murid),
    }));

    res.json({ success: true, data: formatted });
  } catch (error) {
    console.error('Get schedules error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengambil jadwal.' });
  }
});

// POST /api/schedules (Guru membuat jadwal baru)
router.post('/schedules', async (req, res) => {
  try {
    const {
      guru_id,
      murid_id,
      mata_pelajaran,
      topik,
      hari,
      jam_mulai,
      jam_selesai,
      catatan_persiapan,
    } = req.body;

    const [result] = await db.query(
      `INSERT INTO schedules
        (guru_id, murid_id, mata_pelajaran, topik, hari, jam_mulai, jam_selesai, catatan_persiapan, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'terjadwal')`,
      [
        guru_id,
        murid_id,
        mata_pelajaran,
        topik,
        hari,
        jam_mulai,
        jam_selesai,
        catatan_persiapan || '',
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Jadwal berhasil disimpan!',
      id: result.insertId,
    });
  } catch (error) {
    console.error('Create schedule error:', error);
    res.status(500).json({ success: false, message: 'Gagal menyimpan jadwal.' });
  }
});

// PATCH /api/schedules/:id/status (Ubah status terjadwal <-> selesai)
router.patch('/schedules/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    await db.query('UPDATE schedules SET status = ? WHERE id = ?', [status, id]);
    res.json({ success: true, message: 'Status jadwal diperbarui.' });
  } catch (error) {
    console.error('Update schedule status error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengubah status jadwal.' });
  }
});

// =====================================================
// 3. MATERI BELAJAR (MATERIALS)
// =====================================================
// GET /api/materials?role=guru&user_id=1  atau  ?role=murid&user_id=2
router.get('/materials', async (req, res) => {
  try {
    const { role, user_id } = req.query;
    let sql = `
      SELECT mat.*,
             g.nama AS nama_guru,
             m.nama AS nama_murid,
             m.jenjang AS jenjang_murid
      FROM materials mat
      JOIN users g ON mat.guru_id = g.id
      JOIN users m ON mat.murid_id = m.id
    `;
    const params = [];

    if (role === 'guru' && user_id) {
      sql += ' WHERE mat.guru_id = ?';
      params.push(user_id);
    } else if (role === 'murid' && user_id) {
      sql += ' WHERE mat.murid_id = ?';
      params.push(user_id);
    }

    sql += ' ORDER BY mat.id DESC';
    const [rows] = await db.query(sql, params);

    res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Get materials error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengambil materi.' });
  }
});

// POST /api/materials (Guru kirim materi baru ke murid)
router.post('/materials', async (req, res) => {
  try {
    const {
      guru_id,
      murid_id,
      mata_pelajaran,
      judul,
      ringkasan,
      file_pdf_name,
      tautan_video,
      tanggal_label,
    } = req.body;

    const [result] = await db.query(
      `INSERT INTO materials
        (guru_id, murid_id, mata_pelajaran, judul, ringkasan, file_pdf_name, tautan_video, tanggal_label)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        guru_id,
        murid_id,
        mata_pelajaran,
        judul,
        ringkasan,
        file_pdf_name || null,
        tautan_video || null,
        tanggal_label || '25 Nov 2026',
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Materi berhasil dikirim!',
      id: result.insertId,
    });
  } catch (error) {
    console.error('Create material error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengirim materi.' });
  }
});

// DELETE /api/materials/:id
router.delete('/materials/:id', async (req, res) => {
  try {
    await db.query('DELETE FROM materials WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Materi dihapus.' });
  } catch (error) {
    console.error('Delete material error:', error);
    res.status(500).json({ success: false, message: 'Gagal menghapus materi.' });
  }
});

// =====================================================
// 4. TUGAS & PENILAIAN (ASSIGNMENTS)
// =====================================================
// GET /api/assignments?role=guru&user_id=1  atau  ?role=murid&user_id=2
router.get('/assignments', async (req, res) => {
  try {
    const { role, user_id } = req.query;
    let sql = `
      SELECT a.*,
             g.nama AS nama_guru,
             m.nama AS nama_murid,
             m.jenjang AS jenjang_murid
      FROM assignments a
      JOIN users g ON a.guru_id = g.id
      JOIN users m ON a.murid_id = m.id
    `;
    const params = [];

    if (role === 'guru' && user_id) {
      sql += ' WHERE a.guru_id = ?';
      params.push(user_id);
    } else if (role === 'murid' && user_id) {
      sql += ' WHERE a.murid_id = ?';
      params.push(user_id);
    }

    sql += ' ORDER BY a.id DESC';
    const [rows] = await db.query(sql, params);

    res.json({ success: true, data: rows });
  } catch (error) {
    console.error('Get assignments error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengambil daftar tugas.' });
  }
});

// POST /api/assignments (Guru membuat tugas baru)
router.post('/assignments', async (req, res) => {
  try {
    const {
      guru_id,
      murid_id,
      mata_pelajaran,
      judul,
      instruksi,
      tenggat,
      file_soal_name,
    } = req.body;

    const [result] = await db.query(
      `INSERT INTO assignments
        (guru_id, murid_id, mata_pelajaran, judul, instruksi, tenggat, file_soal_name, status)
       VALUES (?, ?, ?, ?, ?, ?, ?, 'menunggu')`,
      [
        guru_id,
        murid_id,
        mata_pelajaran,
        judul,
        instruksi,
        tenggat,
        file_soal_name || null,
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Tugas berhasil dikirim ke murid!',
      id: result.insertId,
    });
  } catch (error) {
    console.error('Create assignment error:', error);
    res.status(500).json({ success: false, message: 'Gagal membuat tugas.' });
  }
});

// PUT /api/assignments/:id/submit (Murid mengumpulkan jawaban)
router.put('/assignments/:id/submit', async (req, res) => {
  try {
    const { id } = req.params;
    const {
      catatan_murid,
      file_jawaban_name,
      ukuran_jawaban,
      waktu_dikumpulkan,
    } = req.body;

    await db.query(
      `UPDATE assignments
       SET status = 'perlu_dinilai',
           catatan_murid = ?,
           file_jawaban_name = ?,
           ukuran_jawaban = ?,
           waktu_dikumpulkan = ?
       WHERE id = ?`,
      [
        catatan_murid || '',
        file_jawaban_name || null,
        ukuran_jawaban || '1.5 MB',
        waktu_dikumpulkan || 'Baru saja',
        id,
      ]
    );

    res.json({ success: true, message: 'Jawaban berhasil dikumpulkan!' });
  } catch (error) {
    console.error('Submit assignment error:', error);
    res.status(500).json({ success: false, message: 'Gagal mengumpulkan tugas.' });
  }
});

// PUT /api/assignments/:id/grade (Guru memberi nilai & catatan evaluasi)
router.put('/assignments/:id/grade', async (req, res) => {
  try {
    const { id } = req.params;
    const { nilai, catatan_guru, tanggal_dinilai } = req.body;

    await db.query(
      `UPDATE assignments
       SET status = 'selesai',
           nilai = ?,
           catatan_guru = ?,
           tanggal_dinilai = ?
       WHERE id = ?`,
      [
        nilai,
        catatan_guru || '',
        tanggal_dinilai || '25 Nov 2026',
        id,
      ]
    );

    res.json({ success: true, message: 'Nilai berhasil disimpan!' });
  } catch (error) {
    console.error('Grade assignment error:', error);
    res.status(500).json({ success: false, message: 'Gagal menyimpan nilai.' });
  }
});

// DELETE /api/assignments/:id
router.delete('/assignments/:id', async (req, res) => {
  try {
    await db.query('DELETE FROM assignments WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Tugas dihapus.' });
  } catch (error) {
    console.error('Delete assignment error:', error);
    res.status(500).json({ success: false, message: 'Gagal menghapus tugas.' });
  }
});

module.exports = router;