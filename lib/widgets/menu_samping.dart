import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';
import '../data/bahasa.dart';
import '../pages/halaman_login.dart';
import '../pages/halaman_produk.dart';
import '../pages/halaman_cek_transaksi.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // ini fungsi buat cek apakah user sudah login (ada token atau tidak)
  Future<bool> cekSudahLogin() async {
    String token = await ApiService.ambilToken();
    return token.isNotEmpty;
  }

  // ini fungsi buat ambil nama user yang sedang login
  Future<String> ambilNamaUser() async {
    return await ApiService.ambilNamaUser();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF2D0000),
      child: SafeArea(
        child: FutureBuilder<bool>(
          future: cekSudahLogin(),
          builder: (ctx, snapshot) {
            bool sudahLogin = snapshot.data ?? false;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header drawer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: const Color(0xFF1A0000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StackStore',
                        style: GoogleFonts.blackOpsOne(color: Colors.red, fontSize: 25),
                      ),
                      if (sudahLogin)
                        FutureBuilder<String>(
                          future: ambilNamaUser(),
                          builder: (ctx, snap) {
                            return Text(
                              'Halo, ${snap.data ?? ''}',
                              style: const TextStyle(color: Colors.white60, fontSize: 12),
                            );
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Menu Beranda
                _buatMenuItem(
                  icon: Icons.home,
                  label: Bahasa.get('beranda'),
                  onTap: () => Navigator.pop(context),
                ),

                // Menu Flash Sale
                _buatMenuItem(
                  icon: Icons.flash_on,
                  label: 'Flash Sale',
                  onTap: () {
                    Navigator.pop(context);
                    // Tutup drawer, flash sale ada di halaman utama (scroll ke bawah)
                  },
                ),

                // Menu Cek Transaksi
                _buatMenuItem(
                  icon: Icons.receipt_long,
                  label: 'Cek Transaksi',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CekTransaksiPage()));
                  },
                ),

                // Menu Kelola Produk hanya muncul jika sudah login
                if (sudahLogin) ...[
                  const Divider(color: Colors.white24),
                  _buatMenuItem(
                    icon: Icons.inventory_2,
                    label: Bahasa.get('kelola_produk'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductsPage()));
                    },
                  ),
                ],

                const Divider(color: Colors.white24),

                // Menu Bantuan dihapus

                if (sudahLogin)
                  _buatMenuItem(
                    icon: Icons.logout,
                    label: Bahasa.get('keluar'),
                    onTap: () async {
                      await ApiService.hapusToken();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                          (route) => false,
                        );
                      }
                    },
                  )
                else
                  _buatMenuItem(
                    icon: Icons.login,
                    label: Bahasa.get('masuk'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Fungsi pembantu untuk membuat item menu di drawer
  Widget _buatMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      onTap: onTap,
    );
  }
}
