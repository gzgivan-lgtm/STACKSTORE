import 'package:flutter/material.dart';
import '../data/data_game.dart';
import '../data/bahasa.dart';
import '../services/koneksi_api.dart';
import '../pages/halaman_topup.dart';
import '../pages/halaman_pln.dart';

const String serverBase = 'https://stackstore-backend.vercel.app';

class GameGridSection extends StatefulWidget {
  const GameGridSection({super.key});

  @override
  State<GameGridSection> createState() => _GameGridSectionState();
}

class _GameGridSectionState extends State<GameGridSection> {
  String _selectedTab = 'Top Up Game';
  String _hoveredGame = '';
  List<dynamic> _gameDariApi = [];
  bool _loadingApi = false;

  final List<String> _tabs = ['Top Up Game', 'Kebutuhan'];

  @override
  void initState() {
    super.initState();
    _muatGame();
  }

  void _muatGame() async {
    setState(() => _loadingApi = true);
    try {
      final data = await ApiService.ambilGamePublik();
      setState(() => _gameDariApi = data);
    } catch (e) {
      // Kalau API gagal, tetap tampil data lokal
    }
    setState(() => _loadingApi = false);
  }

  @override
  Widget build(BuildContext context) {
    // API games take priority; local data fills in anything not already listed
    final namaApiSet = _gameDariApi.map((g) => g['nama'].toString().toLowerCase()).toSet();
    final gameLokal = gameGridData.where((g) => !namaApiSet.contains(g['nama']!.toLowerCase())).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 4),
            child: Text(
              Bahasa.get('populer'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _tabs.map((tab) {
                final active = _selectedTab == tab;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTab = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? Colors.red : const Color(0xFF2D0000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(tab, style: TextStyle(
                      color: active ? Colors.white : Colors.white70,
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    )),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          if (_selectedTab == 'Kebutuhan')
            _buildGridKebutuhan(context)
          else if (_loadingApi)
            const Center(child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
                  SizedBox(height: 8),
                  Text('Memuat daftar game...', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ))
          else
            LayoutBuilder(
              builder: (context, constraints) {
                int kolom = constraints.maxWidth > 600 ? 6 : 3;

                int totalItem = _gameDariApi.length + gameLokal.length;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalItem,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: kolom,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.75,
                  ),
                  itemBuilder: (ctx, i) {
                    if (i < gameLokal.length) {
                      final g = gameLokal[i];
                      return _buildCardLokal(ctx, g['nama']!, g['pub']!);
                    }
                    final g = _gameDariApi[i - gameLokal.length];
                    return _buildCardApi(ctx, g);
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCardApi(BuildContext ctx, Map<String, dynamic> g) {
    final String nama = g['nama'] ?? '';
    final String pub = g['publisher'] ?? '';
    final String? gambarUrl = g['gambar'] != null ? '$serverBase${g['gambar']}' : null;
    final hovered = _hoveredGame == 'api_$nama';

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredGame = 'api_$nama'),
      onExit: (_) => setState(() => _hoveredGame = ''),
      child: GestureDetector(
        onTap: () => Navigator.push(ctx, MaterialPageRoute(
          builder: (_) => HalamanTopup(namaGame: nama, publisher: pub),
        )),
        child: AnimatedScale(
          scale: hovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2D0000),
              borderRadius: BorderRadius.circular(12),
              border: hovered ? Border.all(color: Colors.red.withValues(alpha: 0.6), width: 1.5) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: gambarUrl != null
                        ? Image.network(gambarUrl, width: double.infinity, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _ikonDefault())
                        : _ikonDefault(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(nama, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11), overflow: TextOverflow.ellipsis),
                    Text(pub, style: const TextStyle(color: Colors.white54, fontSize: 10), overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardLokal(BuildContext ctx, String nama, String pub) {
    final img = gameImg[nama];
    final hovered = _hoveredGame == nama;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredGame = nama),
      onExit: (_) => setState(() => _hoveredGame = ''),
      child: GestureDetector(
        onTap: () => Navigator.push(ctx, MaterialPageRoute(
          builder: (_) => HalamanTopup(namaGame: nama, publisher: pub),
        )),
        child: AnimatedScale(
          scale: hovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2D0000),
              borderRadius: BorderRadius.circular(12),
              border: hovered ? Border.all(color: Colors.red.withValues(alpha: 0.6), width: 1.5) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: img != null
                        ? Image.asset(img, width: double.infinity, fit: BoxFit.cover)
                        : _ikonDefault(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(nama, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11), overflow: TextOverflow.ellipsis),
                    Text(pub, style: const TextStyle(color: Colors.white54, fontSize: 10), overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ikonDefault() {
    return Container(
      color: const Color(0xFF1A0000),
      child: const Center(child: Icon(Icons.games, color: Colors.white38, size: 36)),
    );
  }

  Widget _buildGridKebutuhan(BuildContext ctx) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int kolom = constraints.maxWidth > 600 ? 6 : 3;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: kolom,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.75,
          children: [
            MouseRegion(
              onEnter: (_) => setState(() => _hoveredGame = 'pln'),
              onExit: (_) => setState(() => _hoveredGame = ''),
              child: GestureDetector(
                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const HalamanPLN())),
                child: AnimatedScale(
                  scale: _hoveredGame == 'pln' ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D0000),
                      borderRadius: BorderRadius.circular(12),
                      border: _hoveredGame == 'pln' ? Border.all(color: Colors.red.withValues(alpha: 0.6), width: 1.5) : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.asset('assets/img/pln.png', width: double.infinity, fit: BoxFit.cover),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(6, 6, 6, 8),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('PLN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11), overflow: TextOverflow.ellipsis),
                            Text('Token Listrik', style: TextStyle(color: Colors.white54, fontSize: 10), overflow: TextOverflow.ellipsis),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
