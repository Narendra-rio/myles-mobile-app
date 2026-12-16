const express = require('express');
const cors = require('cors');
require('dotenv').config();

const db = require('./db');
const authRoutes = require('./routes/auth_routes');
const mylesRoutes = require('./routes/myles_routes');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Endpoint tes status server & koneksi MySQL
app.get('/', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({
      status: 'OK',
      message: 'MyLes API berjalan & terhubung ke database myles_db!',
    });
  } catch (error) {
    res.status(500).json({
      status: 'ERROR',
      message: 'Gagal terhubung ke MySQL. Pastikan Laragon sudah menyala.',
      detail: error.message,
    });
  }
});

// Daftarkan seluruh rute API
app.use('/api/auth', authRoutes);
app.use('/api', mylesRoutes);

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server MyLes API berjalan di http://localhost:${PORT}`);
});