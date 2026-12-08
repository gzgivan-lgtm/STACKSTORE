import 'package:flutter/material.dart';
import '../data/data_game.dart';
import '../data/bahasa.dart';
import '../services/koneksi_api.dart';

class FlashSaleSection extends StatefulWidget {
  const FlashSaleSection({super.key});

  @override
  State<FlashSaleSection> createState() => _FlashSaleSectionState();
}

class _FlashSaleSectionState extends State<FlashSaleSection> {
  List<Map<String, String>> _listFlashSale = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _muatFlashSale();
  }

  void _muatFlashSale() async {
    setState(() => _loading = true);
    try {
      final dataApi = await ApiService.ambilFlashSalePublik();

      final dariApi = dataApi.map<Map<String, String>>((item) {
        return {
          'game': item['game']?.toString() ?? '',
          'item': item['item']?.toString() ?? '',
          'asli': 'Rp ${_formatAngka(item['harga_asli'])}',
          'diskon': 'Rp ${_formatAngka(item['harga_diskon'])}',
          'hemat': item['hemat']?.toString() ?? '',
        };
      }).toList();

      setState(() {
        _listFlashSale = [...dariApi, ...flashSaleData];
      });
    } catch (e) {
      // Kalau API gagal, pakai data lokal saja
      setState(() => _listFlashSale = List<Map<String, String>>.from(flashSaleData));
    }
    setState(() => _loading = false);
  }

  String _formatAngka(dynamic angka) {
    int n = int.tryParse(angka.toString()) ?? 0;
    String s = n.toString();
    String hasil = '';
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (c > 0 && c % 3 == 0) hasil = '.' + hasil;
      hasil = s[i] + hasil;
      c++;
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF2D0000),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.flash_on, size: 18, color: Color(0xFFFFD700)),
                const SizedBox(width: 8),
                Text(Bahasa.get('flash_sale'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                  ),
                  child: const Text('Terbatas', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF250000),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
            ),
            child: Text(
              Bahasa.get('pesan_sekarang'),
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ),
        _loading
            ? const SizedBox(
                height: 60,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
                      SizedBox(height: 8),
                      Text('Memuat flash sale...', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
              )
            : SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: _listFlashSale.length,
                  itemBuilder: (ctx, i) => _FlashCard(item: _listFlashSale[i]),
                ),
              ),
      ],
    );
  }
}

// Card item flash sale (tidak berubah)
class _FlashCard extends StatelessWidget {
  final Map<String, String> item;
  const _FlashCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final img = gameImg[item['game']];
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2D0000),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0, left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
              ),
              child: Text(item['hemat']!, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 36, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: img != null
                      ? Image.asset(img, width: 36, height: 36)
                      : const Icon(Icons.diamond, color: Colors.blue, size: 36)),
                  const SizedBox(height: 4),
                  Text(item['game']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(item['asli']!, style: const TextStyle(color: Colors.grey, fontSize: 10, decoration: TextDecoration.lineThrough, decorationColor: Colors.grey)),
                  Text(item['diskon']!, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(item['item']!, style: const TextStyle(color: Colors.white70, fontSize: 9), overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _showDialog(context, item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Pesan', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext ctx, Map<String, String> item) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D0000),
        title: Text('Pesan ${item['game']}', style: const TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Item  : ${item['item']}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text('Harga : ${item['diskon']}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Yakin ingin memesan?', style: TextStyle(color: Colors.white)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(backgroundColor: Colors.green, content: Text('Pesanan ${item['game']} berhasil dibuat!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Pesan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
