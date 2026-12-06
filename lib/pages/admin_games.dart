import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../services/koneksi_api.dart';

const String serverBase = 'http://localhost:3000';

class AdminGames extends StatefulWidget {
  const AdminGames({super.key});
  @override
  State<AdminGames> createState() => _AdminGamesState();
}

class _AdminGamesState extends State<AdminGames> {
  List<dynamic> listGame = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muat();
  }

  void muat() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.ambilSemuaGame();
      setState(() { listGame = data; loading = false; });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  void tampilForm({Map<String, dynamic>? game}) {
    final namaCtrl = TextEditingController(text: game?['nama'] ?? '');
    final pubCtrl = TextEditingController(text: game?['publisher'] ?? '');
    Uint8List? gambarBytes;
    String? namaFile;
    bool loadingForm = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: Text(game == null ? 'Tambah Game' : 'Edit Game',
              style: const TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _field('Nama Game', namaCtrl),
              const SizedBox(height: 10),
              _field('Publisher', pubCtrl),
              const SizedBox(height: 10),
              // Tombol pilih gambar
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    final bytes = await picked.readAsBytes();
                    setS(() { gambarBytes = bytes; namaFile = picked.name; });
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(children: [
                    const Icon(Icons.image, color: Colors.white54),
                    const SizedBox(width: 8),
                    Text(namaFile ?? (game?['gambar'] != null ? 'Ganti gambar' : 'Pilih gambar'),
                        style: const TextStyle(color: Colors.white60)),
                  ]),
                ),
              ),
              if (gambarBytes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(gambarBytes!, height: 80, fit: BoxFit.cover),
                  ),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: loadingForm ? null : () async {
                setS(() => loadingForm = true);
                await ApiService.tambahGame(namaCtrl.text, pubCtrl.text, gambarBytes, namaFile);
                if (ctx.mounted) Navigator.pop(ctx);
                muat();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(game == null ? 'Tambah' : 'Simpan', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void hapus(int id, String nama) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Hapus Game', style: TextStyle(color: Colors.white)),
        content: Text('Hapus "$nama"?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) { await ApiService.hapusGame(id); muat(); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () => tampilForm(),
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
                    const Text('Kelola Game', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const Spacer(),
                    Text('${listGame.length} game', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ]),
                ),
                Expanded(
                  child: listGame.isEmpty
                      ? const Center(child: Text('Belum ada game.', style: TextStyle(color: Colors.white54)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: listGame.length,
                          itemBuilder: (ctx, i) {
                            final g = listGame[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(children: [
                                // Gambar game
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: g['gambar'] != null
                                      ? Image.network('$serverBase${g['gambar']}', width: 50, height: 50, fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.games, color: Colors.white54, size: 50))
                                      : const Icon(Icons.games, color: Colors.white54, size: 50),
                                ),
                                const SizedBox(width: 14),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(g['nama'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  Text(g['publisher'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                ])),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  onPressed: () => hapus(g['id'], g['nama']),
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

  Widget _field(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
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
