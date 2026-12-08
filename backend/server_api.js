if (!process.env.VERCEL) {
  require('dotenv').config();
}
const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const cors = require('cors');
const mysql = require('mysql2/promise');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const app = express();
app.use(express.json());
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.options('*', cors());

// Sajikan folder uploads sebagai static
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

const SECRET = process.env.JWT_SECRET;

// Multer: simpan file ke folder uploads dengan nama timestamp
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const dir = path.join(__dirname, 'uploads');
    if (!fs.existsSync(dir)) fs.mkdirSync(dir);
    cb(null, dir);
  },
  filename: (req, file, cb) => {
    const nama = Date.now() + path.extname(file.originalname);
    cb(null, nama);
  },
});
const upload = multer({ storage });

// Koneksi ke database MySQL Aiven
const db = mysql.createPool({
  host: process.env.DB_HOST,
  port: parseInt(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  ssl: { rejectUnauthorized: false },
  waitForConnections: true,
  connectionLimit: 10,
});

async function buatTabel() {
  // ALTER gagal diam-diam jika kolom sudah ada — itu memang yang diharapkan
  try {
    await db.execute(`ALTER TABLE users ADD COLUMN role ENUM('user','admin') DEFAULT 'user'`);
  } catch (e) {
    // kolom sudah ada
  }

  await db.execute(`
    CREATE TABLE IF NOT EXISTS users (
      id INT AUTO_INCREMENT PRIMARY KEY,
      name VARCHAR(100) NOT NULL,
      email VARCHAR(100) NOT NULL UNIQUE,
      password VARCHAR(255) NOT NULL,
      role ENUM('user','admin') DEFAULT 'user',
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  `);

  await db.execute(`
    CREATE TABLE IF NOT EXISTS games (
      id INT AUTO_INCREMENT PRIMARY KEY,
      nama VARCHAR(100) NOT NULL,
      publisher VARCHAR(100),
      gambar VARCHAR(255),
      aktif TINYINT DEFAULT 1,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  `);

  await db.execute(`
    CREATE TABLE IF NOT EXISTS flash_sale (
      id INT AUTO_INCREMENT PRIMARY KEY,
      game VARCHAR(100) NOT NULL,
      item VARCHAR(100) NOT NULL,
      harga_asli INT NOT NULL,
      harga_diskon INT NOT NULL,
      hemat VARCHAR(50),
      aktif TINYINT DEFAULT 1
    )
  `);

  await db.execute(`
    CREATE TABLE IF NOT EXISTS transaksi (
      id INT AUTO_INCREMENT PRIMARY KEY,
      user_id INT,
      game VARCHAR(100) NOT NULL,
      item VARCHAR(100) NOT NULL,
      jumlah INT DEFAULT 1,
      total_harga INT NOT NULL,
      metode_bayar VARCHAR(50),
      id_game VARCHAR(50),
      status VARCHAR(20) DEFAULT 'pending',
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
    )
  `);

  await db.execute(`
    CREATE TABLE IF NOT EXISTS products (
      id INT AUTO_INCREMENT PRIMARY KEY,
      game VARCHAR(100) NOT NULL,
      item VARCHAR(100) NOT NULL,
      harga INT NOT NULL,
      stok INT DEFAULT 0,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  `);

  // Seed akun admin jika belum ada
  const [rows] = await db.execute('SELECT id FROM users WHERE email = ?', [process.env.ADMIN_EMAIL]);
  if (rows.length === 0) {
    const hash = await bcrypt.hash(process.env.ADMIN_PASSWORD, 10);
    await db.execute(
      'INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)',
      [process.env.ADMIN_NAME, process.env.ADMIN_EMAIL, hash, 'admin']
    );
    console.log('Akun admin berhasil dibuat.');
  }

  console.log('Semua tabel siap.');
}

// Middleware cek token
function authMiddleware(req, res, next) {
  const authHeader = req.headers['authorization'];
  if (!authHeader) return res.status(401).json({ message: 'Token tidak ada' });
  const token = authHeader.split(' ')[1];
  try {
    req.user = jwt.verify(token, SECRET);
    next();
  } catch {
    return res.status(401).json({ message: 'Token tidak valid' });
  }
}

// Middleware khusus admin
function adminMiddleware(req, res, next) {
  if (req.user?.role !== 'admin') {
    return res.status(403).json({ message: 'Akses ditolak. Hanya admin.' });
  }
  next();
}

// Helper header auth
async function headerAuth(token) {
  return { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` };
}

app.post('/api/register', async (req, res) => {
  const { name, email, password } = req.body;
  if (!name || !email || !password)
    return res.status(400).json({ message: 'Semua field wajib diisi' });
  const [rows] = await db.execute('SELECT id FROM users WHERE email = ?', [email]);
  if (rows.length > 0)
    return res.status(400).json({ message: 'Email sudah terdaftar' });
  const hash = await bcrypt.hash(password, 10);
  await db.execute('INSERT INTO users (name, email, password) VALUES (?, ?, ?)', [name, email, hash]);
  return res.status(201).json({ message: 'Registrasi berhasil' });
});

app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password)
    return res.status(400).json({ message: 'Email dan password wajib diisi' });
  const [rows] = await db.execute('SELECT * FROM users WHERE email = ?', [email]);
  if (rows.length === 0)
    return res.status(401).json({ message: 'Email tidak ditemukan' });
  const user = rows[0];
  const valid = await bcrypt.compare(password, user.password);
  if (!valid)
    return res.status(401).json({ message: 'Password salah' });
  const token = jwt.sign(
    { id: user.id, name: user.name, email: user.email, role: user.role },
    SECRET, { expiresIn: '7d' }
  );
  return res.json({
    message: 'Login berhasil',
    token,
    user: { id: user.id, name: user.name, email: user.email, role: user.role },
  });
});

app.get('/api/public/games', async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM games WHERE aktif = 1 ORDER BY id ASC');
  return res.json({ data: rows });
});

app.get('/api/public/flashsale', async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM flash_sale WHERE aktif = 1 ORDER BY id DESC');
  return res.json({ data: rows });
});

app.get('/api/products', authMiddleware, async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM products ORDER BY id DESC');
  return res.json({ data: rows });
});

app.post('/api/products', authMiddleware, async (req, res) => {
  const { game, item, harga, stok } = req.body;
  if (!game || !item || !harga)
    return res.status(400).json({ message: 'game, item, dan harga wajib diisi' });
  const [result] = await db.execute(
    'INSERT INTO products (game, item, harga, stok) VALUES (?, ?, ?, ?)',
    [game, item, harga, stok || 0]
  );
  return res.status(201).json({ message: 'Produk ditambahkan', data: { id: result.insertId, game, item, harga, stok } });
});

app.put('/api/products/:id', authMiddleware, async (req, res) => {
  const { game, item, harga, stok } = req.body;
  await db.execute('UPDATE products SET game=?, item=?, harga=?, stok=? WHERE id=?',
    [game, item, harga, stok, req.params.id]);
  return res.json({ message: 'Produk diupdate' });
});

app.delete('/api/products/:id', authMiddleware, async (req, res) => {
  await db.execute('DELETE FROM products WHERE id=?', [req.params.id]);
  return res.json({ message: 'Produk dihapus' });
});

app.post('/api/transaksi', authMiddleware, async (req, res) => {
  const { game, item, jumlah, total_harga, metode_bayar, id_game } = req.body;
  const [result] = await db.execute(
    'INSERT INTO transaksi (user_id, game, item, jumlah, total_harga, metode_bayar, id_game, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [req.user.id, game, item, jumlah || 1, total_harga, metode_bayar, id_game, 'pending']
  );
  return res.status(201).json({ message: 'Transaksi berhasil', id: result.insertId });
});

app.get('/api/transaksi/saya', authMiddleware, async (req, res) => {
  const [rows] = await db.execute(
    'SELECT * FROM transaksi WHERE user_id = ? ORDER BY created_at DESC', [req.user.id]
  );
  return res.json({ data: rows });
});

app.get('/api/admin/transaksi', authMiddleware, adminMiddleware, async (req, res) => {
  const [rows] = await db.execute(`
    SELECT t.*, u.name as nama_user, u.email as email_user
    FROM transaksi t LEFT JOIN users u ON t.user_id = u.id
    ORDER BY t.created_at DESC
  `);
  return res.json({ data: rows });
});

app.put('/api/admin/transaksi/:id/status', authMiddleware, adminMiddleware, async (req, res) => {
  const { status } = req.body;
  if (!['pending', 'sukses', 'gagal'].includes(status))
    return res.status(400).json({ message: 'Status tidak valid' });
  await db.execute('UPDATE transaksi SET status = ? WHERE id = ?', [status, req.params.id]);
  return res.json({ message: 'Status transaksi diupdate' });
});

app.get('/api/transaksi/:id', authMiddleware, async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM transaksi WHERE id = ? AND user_id = ?', [req.params.id, req.user.id]);
  if (rows.length === 0) return res.status(404).json({ message: 'Transaksi tidak ditemukan' });
  return res.json({ data: rows[0] });
});

app.get('/api/admin/users', authMiddleware, adminMiddleware, async (req, res) => {
  const [rows] = await db.execute('SELECT id, name, email, role, created_at FROM users ORDER BY id DESC');
  return res.json({ data: rows });
});

app.get('/api/admin/games', authMiddleware, adminMiddleware, async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM games ORDER BY id DESC');
  return res.json({ data: rows });
});

app.post('/api/admin/games', authMiddleware, adminMiddleware, upload.single('gambar'), async (req, res) => {
  const { nama, publisher } = req.body;
  if (!nama) return res.status(400).json({ message: 'Nama game wajib diisi' });
  const gambar = req.file ? `/uploads/${req.file.filename}` : null;
  const [result] = await db.execute(
    'INSERT INTO games (nama, publisher, gambar) VALUES (?, ?, ?)',
    [nama, publisher || '', gambar]
  );
  return res.status(201).json({ message: 'Game ditambahkan', data: { id: result.insertId, nama, publisher, gambar } });
});

app.put('/api/admin/games/:id', authMiddleware, adminMiddleware, upload.single('gambar'), async (req, res) => {
  const { nama, publisher } = req.body;
  let gambar = req.body.gambar_lama;
  if (req.file) gambar = `/uploads/${req.file.filename}`;
  await db.execute('UPDATE games SET nama=?, publisher=?, gambar=? WHERE id=?',
    [nama, publisher, gambar, req.params.id]);
  return res.json({ message: 'Game diupdate' });
});

app.delete('/api/admin/games/:id', authMiddleware, adminMiddleware, async (req, res) => {
  await db.execute('DELETE FROM games WHERE id=?', [req.params.id]);
  return res.json({ message: 'Game dihapus' });
});

app.get('/api/admin/flashsale', authMiddleware, adminMiddleware, async (req, res) => {
  const [rows] = await db.execute('SELECT * FROM flash_sale ORDER BY id DESC');
  return res.json({ data: rows });
});

app.post('/api/admin/flashsale', authMiddleware, adminMiddleware, async (req, res) => {
  const { game, item, harga_asli, harga_diskon, hemat } = req.body;
  if (!game || !item || !harga_asli || !harga_diskon)
    return res.status(400).json({ message: 'Semua field wajib diisi' });
  await db.execute(
    'INSERT INTO flash_sale (game, item, harga_asli, harga_diskon, hemat) VALUES (?, ?, ?, ?, ?)',
    [game, item, harga_asli, harga_diskon, hemat || '']
  );
  return res.status(201).json({ message: 'Flash sale ditambahkan' });
});

app.delete('/api/admin/flashsale/:id', authMiddleware, adminMiddleware, async (req, res) => {
  await db.execute('DELETE FROM flash_sale WHERE id=?', [req.params.id]);
  return res.json({ message: 'Flash sale dihapus' });
});

app.get('/api/admin/statistik', authMiddleware, adminMiddleware, async (req, res) => {
  const [[{ total_user }]] = await db.execute('SELECT COUNT(*) as total_user FROM users WHERE role = "user"');
  const [[{ total_transaksi }]] = await db.execute('SELECT COUNT(*) as total_transaksi FROM transaksi');
  const [[{ total_pendapatan }]] = await db.execute('SELECT SUM(total_harga) as total_pendapatan FROM transaksi WHERE status = "sukses"');
  const [[{ total_game }]] = await db.execute('SELECT COUNT(*) as total_game FROM games');
  return res.json({ total_user, total_transaksi, total_pendapatan: total_pendapatan || 0, total_game });
});

let tabelSudahDibuat = false;

async function pastikanTabel() {
  if (tabelSudahDibuat) return;
  await buatTabel();
  tabelSudahDibuat = true;
}

app.use(async (req, res, next) => {
  try {
    await pastikanTabel();
    next();
  } catch (err) {
    console.error('DB init error:', err.message);
    next();
  }
});

buatTabel().then(() => {
  if (!process.env.VERCEL) {
    const PORT = process.env.PORT || 3000;
    app.listen(PORT, () => {
      console.log(`Server berjalan di http://localhost:${PORT}`);
    });
  }
}).catch(err => {
  console.error('Gagal konek ke database:', err.message);
});

// Export untuk Vercel serverless
module.exports = app;
