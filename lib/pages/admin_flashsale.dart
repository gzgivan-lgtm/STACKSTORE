import 'package:flutter/material.dart';
import '../services/koneksi_api.dart';
import '../data/data_game.dart';

class AdminFlashSale extends StatefulWidget {
  const AdminFlashSale({super.key});
  @override
  State<AdminFlashSale> createState() => _AdminFlashSaleState();
}

class _AdminFlashSaleState extends State<AdminFlashSale> {
  List<dynamic> list = [];
  List<dynamic> daftarGame = [];
  bool loading = true;

  @override
  void initState() { super.initState(); muat(); }

  void muat() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.ambilFlashSale();
      final games = await ApiService.ambilSemuaGame();
      setState(() { list = data; daftarGame = games; loading = false; });
    } catch (e) { setState(() => loading = false); }
  }

  void tampilForm() {
    // Gabungkan game dari API + game lokal
    final namaGameLokal = gameGridData.map((g) => g['nama']!).toList();
    final namaGameApi = daftarGame.map((g) => g['nama'].toString()).toList();
    final semuaGame = {...namaGameLokal, ...namaGameApi}.toList()..sort();

    String? gameDipilih = semuaGame.isNotEmpty ? semuaGame.first : null;
    final itemCtrl = TextEditingController();
    final asliCtrl = TextEditingController();
    final diskonCtrl = TextEditingController();
    final hematCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: const Text('Tambah Flash Sale', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Dropdown pilih game
              DropdownButtonFormField<String>(
                value: gameDipilih,
                dropdownColor: const Color(0xFF1A1A1A),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Pilih Game',
                  labelStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF0F0F0F),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
                items: semuaGame.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(color: Colors.white)))).toList(),
                onChanged: (val) => setDialogState(() => gameDipilih = val),
              ),
              const SizedBox(height: 8),
              _field('Nama Item', itemCtrl),
              const SizedBox(height: 8),
              _field('Harga Asli (angka)', asliCtrl, angka: true),
              const SizedBox(height: 8),
              _field('Harga Diskon (angka)', diskonCtrl, angka: true),
              const SizedBox(height: 8),
              _field('Keterangan Hemat (contoh: HEMAT\\nRp 1.200)', hematCtrl),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () async {
                if (gameDipilih == null) return;
                await ApiService.tambahFlashSale(
                  gameDipilih!, itemCtrl.text,
                  int.tryParse(asliCtrl.text) ?? 0,
                  int.tryParse(diskonCtrl.text) ?? 0,
                  hematCtrl.text,
                );
                if (context.mounted) Navigator.pop(context);
                muat();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Tambah', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: tampilForm,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    const Text('Kelola Flash Sale', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const Spacer(),
                    Text('${list.length} item', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ]),
                ),
                Expanded(
                  child: list.isEmpty
                      ? const Center(child: Text('Belum ada flash sale.', style: TextStyle(color: Colors.white54)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: list.length,
                          itemBuilder: (ctx, i) {
                            final f = list[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(10)),
                              child: Row(children: [
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('${f['game']} — ${f['item']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  Text('Rp ${f['harga_asli']} → Rp ${f['harga_diskon']}', style: const TextStyle(color: Colors.red, fontSize: 12)),
                                ])),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  onPressed: () async {
                                    await ApiService.hapusFlashSale(f['id']);
                                    muat();
                                  },
                                ),
                              ]),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool angka = false}) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      keyboardType: angka ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF0F0F0F),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red)),
      ),
    );
  }
}
