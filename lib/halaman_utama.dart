import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/slider_banner.dart';
import 'widgets/bagian_flashsale.dart';
import 'widgets/grid_game.dart';
import 'widgets/bagian_bawah.dart';
import 'widgets/menu_samping.dart';
import 'data/bahasa.dart';
import 'data/bahasa_notifier.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/img/GIF-aset.gif', width: 28, height: 28),
            const SizedBox(width: 8),
            Text('StackStore', style: GoogleFonts.rubikMonoOne(color: Colors.white, fontSize: 20)),
          ],
        ),
        actions: [
          // Dropdown pilih bahasa
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: Bahasa.aktif,
              dropdownColor: const Color(0xFF2D0000),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'id', child: Text('🇮🇩 ID', style: TextStyle(color: Colors.white, fontSize: 12))),
                DropdownMenuItem(value: 'en', child: Text('🇺🇸 EN', style: TextStyle(color: Colors.white, fontSize: 12))),
              ],
              onChanged: (val) {
                if (val != null) {
                  bahasaNotifier.value = val;
                  Bahasa.aktif = val;
                }
              },
            ),
          ),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Konten utama dibatasi 900px
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BannerSlider(),
                    FlashSaleSection(),
                    SizedBox(height: 16),
                    GameGridSection(),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            const FooterSection(),
          ],
        ),
      ),
    );
  }
}
