import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';
import '../pages/halaman_login.dart';
import 'admin_games.dart';
import 'admin_flashsale.dart';
import 'admin_transaksi.dart';
import 'admin_users.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic> statistik = {};
  bool loading = true;
  int _menuAktif = 0;

  final List<Map<String, dynamic>> _menu = [
    {'label': 'Dashboard',  'icon': Icons.dashboard},
    {'label': 'Games',      'icon': Icons.games},
    {'label': 'Flash Sale', 'icon': Icons.flash_on},
    {'label': 'Transaksi',  'icon': Icons.receipt_long},
    {'label': 'Users',      'icon': Icons.people},
  ];

  @override
  void initState() {
    super.initState();
    muatStatistik();
  }

  void muatStatistik() async {
    try {
      final data = await ApiService.ambilStatistik();
      if (data.containsKey('total_user')) {
        setState(() { statistik = data; loading = false; });
      } else {
        // Token tidak valid atau belum login sebagai admin
        setState(() { statistik = {}; loading = false; });
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  void logout() async {
    await ApiService.hapusToken();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLebar = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Row(
        children: [
          // Sidebar
          if (isLebar) _buildSidebar(),

          // Konten utama
          Expanded(
            child: Column(
              children: [
                // Top bar
                Container(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: MediaQuery.of(context).padding.top + 14,
                    bottom: 14,
                  ),
                  color: const Color(0xFF1A1A1A),
                  child: Row(
                    children: [
                      if (!isLebar)
                        Builder(builder: (ctx) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Scaffold.of(ctx).openDrawer(),
                        )),
                      Text('Admin Panel', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      const Spacer(),
                      const Icon(Icons.admin_panel_settings, color: Colors.red, size: 20),
                      const SizedBox(width: 6),
                      const Text('Admin StackStore', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white54),
                        tooltip: 'Logout',
                        onPressed: logout,
                      ),
                    ],
                  ),
                ),

                // Halaman berdasarkan menu
                Expanded(child: _buildHalaman()),
              ],
            ),
          ),
        ],
      ),
      drawer: isLebar ? null : Drawer(
        backgroundColor: const Color(0xFF1A1A1A),
        child: _buildSidebar(),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 220,
      color: const Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF111111),
            child: Text('StackStore', style: GoogleFonts.rubikMonoOne(color: Colors.red, fontSize: 20)),
          ),
          const SizedBox(height: 8),
          ..._menu.asMap().entries.map((e) {
            final aktif = _menuAktif == e.key;
            return GestureDetector(
              onTap: () => setState(() => _menuAktif = e.key),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: aktif ? Colors.red.withValues(alpha: 0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: aktif ? Border.all(color: Colors.red.withValues(alpha: 0.4)) : null,
                ),
                child: Row(
                  children: [
                    Icon(e.value['icon'] as IconData, color: aktif ? Colors.red : Colors.white54, size: 18),
                    const SizedBox(width: 10),
                    Text(e.value['label'], style: TextStyle(color: aktif ? Colors.white : Colors.white60, fontSize: 13)),
                  ],
                ),
              ),
            );
          }),
          const Spacer(),
          GestureDetector(
            onTap: logout,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [
                Icon(Icons.logout, color: Colors.red, size: 18),
                SizedBox(width: 10),
                Text('Logout', style: TextStyle(color: Colors.red, fontSize: 13)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHalaman() {
    switch (_menuAktif) {
      case 0: return _buildDashboard();
      case 1: return const AdminGames();
      case 2: return const AdminFlashSale();
      case 3: return const AdminTransaksi();
      case 4: return const AdminUsers();
      default: return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    if (loading) return const Center(child: CircularProgressIndicator(color: Colors.red));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Selamat datang, Admin', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Berikut ringkasan aktivitas StackStore hari ini.', style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 24),

          // Kartu statistik
          LayoutBuilder(builder: (ctx, c) {
            int col = c.maxWidth > 600 ? 4 : 2;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: col,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.6,
              children: [
                _kartuStat('Total User', '${statistik['total_user'] ?? 0}', Icons.people, Colors.blue),
                _kartuStat('Total Transaksi', '${statistik['total_transaksi'] ?? 0}', Icons.receipt_long, Colors.green),
                _kartuStat('Total Game', '${statistik['total_game'] ?? 0}', Icons.games, Colors.orange),
                _kartuStat('Total Pendapatan', _formatRp(statistik['total_pendapatan'] ?? 0), Icons.attach_money, Colors.red),
              ],
            );
          }),

          const SizedBox(height: 28),
          Text('Menu Cepat', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _tombolCepat('Tambah Game', Icons.add_circle, () => setState(() => _menuAktif = 1)),
            _tombolCepat('Atur Flash Sale', Icons.flash_on, () => setState(() => _menuAktif = 2)),
            _tombolCepat('Lihat Transaksi', Icons.receipt_long, () => setState(() => _menuAktif = 3)),
            _tombolCepat('Daftar User', Icons.people, () => setState(() => _menuAktif = 4)),
          ]),
        ],
      ),
    );
  }

  Widget _kartuStat(String label, String nilai, IconData icon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: warna.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: warna, size: 20),
          const Spacer(),
        ]),
        const SizedBox(height: 10),
        Text(nilai, style: TextStyle(color: warna, fontWeight: FontWeight.bold, fontSize: 20)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }

  Widget _tombolCepat(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ]),
      ),
    );
  }

  String _formatRp(dynamic angka) {
    int n = int.tryParse(angka.toString()) ?? 0;
    String s = n.toString();
    String hasil = '';
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (c > 0 && c % 3 == 0) hasil = '.' + hasil;
      hasil = s[i] + hasil;
      c++;
    }
    return 'Rp $hasil';
  }
}
