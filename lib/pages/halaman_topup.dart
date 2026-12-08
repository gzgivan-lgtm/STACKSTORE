import 'package:flutter/material.dart';
import '../data/data_game.dart';
import '../services/koneksi_api.dart';
import 'halaman_status_transaksi.dart';

class HalamanTopup extends StatefulWidget {
  final String namaGame;
  final String publisher;

  const HalamanTopup({super.key, required this.namaGame, required this.publisher});

  @override
  State<HalamanTopup> createState() => _HalamanTopupState();
}

class _HalamanTopupState extends State<HalamanTopup> {
  final idController = TextEditingController();
  int? indexDipilih;
  int jumlah = 1;
  late TextEditingController jumlahController;
  String? metodeDipilih;

  // Menyimpan status buka/tutup tiap kategori pembayaran
  Map<String, bool> bukaKategori = {
    'E-Wallet': false,
    'Virtual Account': false,
    'Convenience Store': false,
    'Credit Card': false,
  };

  // Data metode pembayaran per kategori
  final Map<String, List<String>> kategoriPembayaran = {
    'E-Wallet': ['GoPay', 'ShopeePay', 'OVO', 'DANA', 'LinkAja'],
    'Virtual Account': ['BNI', 'Permata', 'BCA', 'Mandiri', 'BSI', 'BRI'],
    'Convenience Store': ['Alfamart', 'Indomaret'],
    'Credit Card': ['Visa', 'Mastercard'],
  };

  @override
  void initState() {
    super.initState();
    jumlahController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    idController.dispose();
    jumlahController.dispose();
    super.dispose();
  }

  String formatHarga(int harga) {
    final s = harga.toString();
    String hasil = '';
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (c > 0 && c % 3 == 0) hasil = '.' + hasil;
      hasil = s[i] + hasil;
      c++;
    }
    return 'Rp $hasil';
  }

  void pesan(List<Map<String, dynamic>> listTopup) {
    if (idController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Masukkan ID Game dulu!')),
      );
      return;
    }
    if (indexDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Pilih nominal dulu!')),
      );
      return;
    }
    if (metodeDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Pilih metode pembayaran dulu!')),
      );
      return;
    }

    final item = listTopup[indexDipilih!];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D0000),
        title: const Text('Konfirmasi Pesanan', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _baris('Game', widget.namaGame),
            _baris('ID', idController.text.trim()),
            _baris('Item', item['item']),
            _baris('Jumlah', jumlah.toString()),
            _baris('Total', formatHarga(item['harga'] * jumlah)),
            _baris('Bayar via', metodeDipilih!),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _prosesTransaksi(item);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Pesan Sekarang', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _prosesTransaksi(Map<String, dynamic> item) async {
    try {
      final hasil = await ApiService.buatTransaksi(
        game: widget.namaGame,
        item: item['item'],
        jumlah: jumlah,
        totalHarga: item['harga'] * jumlah,
        metodeBayar: metodeDipilih!,
        idGame: idController.text.trim(),
      );
      if (hasil['status'] == 201 && mounted) {
        // Ambil ID transaksi terbaru milik user
        final transaksiList = await ApiService.ambilTransaksiSaya();
        final transaksiId = transaksiList.isNotEmpty ? transaksiList.first['id'] as int : 0;
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HalamanStatusTransaksi(
                transaksiId: transaksiId,
                namaGame: widget.namaGame,
                item: item['item'],
                totalHarga: item['harga'] * jumlah,
                metode: metodeDipilih!,
                idGame: idController.text.trim(),
                jumlah: jumlah,
              ),
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Colors.red, content: Text('Gagal membuat transaksi. Pastikan kamu sudah login.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Colors.red, content: Text('Gagal membuat transaksi. Pastikan kamu sudah login.')),
        );
      }
    }
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13))),
        const Text(': ', style: TextStyle(color: Colors.white54)),
        Expanded(child: Text(nilai, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
      ]),
    );
  }

  Widget _stepHeader(String nomor, String judul) {
    return Row(children: [
      Container(
        width: 24, height: 24,
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
        child: Center(child: Text(nomor, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
      ),
      const SizedBox(width: 10),
      Text(judul, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
    ]);
  }

  Widget _badge(IconData icon, String label, Color warna) {
    return Row(children: [
      Icon(icon, color: warna, size: 14),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
    ]);
  }

  Widget _kontenKiri(List<Map<String, dynamic>> listTopup, String? pathGambar, Map<String, dynamic>? itemDipilih) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info game
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: pathGambar != null
                        ? Image.asset(pathGambar, width: 80, height: 80, fit: BoxFit.cover)
                        : const Icon(Icons.games, color: Colors.white54, size: 80),
                  ),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.namaGame.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(widget.publisher, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ]),
                ]),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  children: [
                    _badge(Icons.bolt, 'Proses Cepat', Colors.yellow),
                    _badge(Icons.verified, 'Pembayaran Aman', Colors.green),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Step 1 - ID
          _stepHeader('1', 'Masukkan Data Akun'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ID', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: idController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Masukkan ID',
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: const Color(0xFF1A0000),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red)),
                ),
              ),
              const SizedBox(height: 8),
              const Row(children: [
                Icon(Icons.info_outline, color: Colors.red, size: 14),
                SizedBox(width: 4),
                Flexible(child: Text('Pastikan ID yang kamu masukkan sudah benar.', style: TextStyle(color: Colors.red, fontSize: 11))),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Step 2 - Nominal
          _stepHeader('2', 'Pilih Nominal'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Text('Top Up', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: listTopup.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (ctx, i) {
                  final item = listTopup[i];
                  final dipilih = indexDipilih == i;
                  return GestureDetector(
                    onTap: () => setState(() => indexDipilih = i),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: dipilih ? Colors.red.withValues(alpha: 0.2) : const Color(0xFF1A0000),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: dipilih ? Colors.red : Colors.white12, width: dipilih ? 2 : 1),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item['item'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(formatHarga(item['harga']), style: const TextStyle(color: Colors.red, fontSize: 11)),
                        const Spacer(),
                        if (dipilih)
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                              child: const Text('✓', style: TextStyle(color: Colors.white, fontSize: 9)),
                            ),
                          ),
                      ]),
                    ),
                  );
                },
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // Step 3 - Jumlah
          _stepHeader('3', 'Masukkan Jumlah Pembelian'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: jumlahController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '1',
                      hintStyle: TextStyle(color: Colors.white38),
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) {
                      final n = int.tryParse(val);
                      if (n != null && n >= 1) {
                        setState(() => jumlah = n);
                      }
                    },
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () {
                  setState(() {
                    jumlah++;
                    jumlahController.text = jumlah.toString();
                  });
                },
                style: IconButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.all(8)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.white),
                onPressed: jumlah > 1 ? () {
                  setState(() {
                    jumlah--;
                    jumlahController.text = jumlah.toString();
                  });
                } : null,
                style: IconButton.styleFrom(backgroundColor: Colors.grey.shade800, padding: const EdgeInsets.all(8)),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // Step 4 - Pilih Pembayaran
          _stepHeader('4', 'Pilih Pembayaran'),
          const SizedBox(height: 10),

          // QRIS - Best Price
          GestureDetector(
            onTap: () => setState(() => metodeDipilih = 'QRIS'),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: metodeDipilih == 'QRIS' ? Colors.red.withValues(alpha: 0.2) : const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: metodeDipilih == 'QRIS' ? Colors.red : Colors.white12),
              ),
              child: Stack(
                children: [
                  Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: const Color(0xFF1A0000), borderRadius: BorderRadius.circular(8)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset('assets/img/qris_logo.png', fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('QRIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        const Text('QR Code Standar Pembayaran Nasional', style: TextStyle(color: Colors.white54, fontSize: 11)),
                      ]),
                    ),
                    const Text('Min. Rp 100', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  ]),
                ],
              ),
            ),
          ),

          // Kategori pembayaran accordion
          ...kategoriPembayaran.entries.map((entry) {
            String kategori = entry.key;
            List<String> metodes = entry.value;
            bool terbuka = bukaKategori[kategori] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  // Header kategori
                  GestureDetector(
                    onTap: () => setState(() => bukaKategori[kategori] = !terbuka),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Text(kategori, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        const Spacer(),
                        Icon(terbuka ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.white54),
                      ]),
                    ),
                  ),

                  // Isi metode (muncul kalau terbuka)
                  if (terbuka)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: metodes.map((m) {
                          bool dipilih = metodeDipilih == m;
                          return GestureDetector(
                            onTap: () => setState(() => metodeDipilih = m),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: dipilih ? Colors.red.withValues(alpha: 0.2) : const Color(0xFF1A0000),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: dipilih ? Colors.red : Colors.white12),
                              ),
                              child: Text(m, style: TextStyle(
                                color: dipilih ? Colors.white : Colors.white70,
                                fontSize: 12,
                                fontWeight: dipilih ? FontWeight.bold : FontWeight.normal,
                              )),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            );
          }),

          if (metodeDipilih != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Row(children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 6),
                Text('Metode terpilih: $metodeDipilih', style: const TextStyle(color: Colors.green, fontSize: 12)),
              ]),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _kontenKanan(List<Map<String, dynamic>> listTopup, Map<String, dynamic>? itemDipilih) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
      child: Column(children: [
        // Bantuan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
          child: Row(children: [
            const Icon(Icons.headset_mic, color: Colors.white54, size: 20),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Butuh Bantuan?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              Text('Hubungi admin melalui menu Kontak.', style: TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ]),
        ),

        const SizedBox(height: 10),

        // Ringkasan pesanan dan tombol pesan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF2D0000),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          child: itemDipilih == null
              ? const Text('Pilih nominal untuk melihat ringkasan.', style: TextStyle(color: Colors.white38, fontSize: 12))
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(itemDipilih['item'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${formatHarga(itemDipilih['harga'])} x $jumlah', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const Divider(color: Colors.white12),
                  Text('Total: ${formatHarga(itemDipilih['harga'] * jumlah)}',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ]),
        ),

        const SizedBox(height: 10),

        // Tombol pesan
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: () => pesan(listTopup),
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18),
            label: const Text('Pesan Sekarang!', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listTopup = dataTopup[widget.namaGame] ?? [];
    final pathGambar = gameImg[widget.namaGame];
    final itemDipilih = indexDipilih != null ? listTopup[indexDipilih!] : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Text('Top Up ${widget.namaGame}', style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
          // Bagian layout body — 2 kolom di web/tablet, 1 kolom di HP
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _kontenKiri(listTopup, pathGambar, itemDipilih)),
                Expanded(flex: 2, child: _kontenKanan(listTopup, itemDipilih)),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(children: [
              _kontenKiri(listTopup, pathGambar, itemDipilih),
              _kontenKanan(listTopup, itemDipilih),
              const SizedBox(height: 20),
            ]),
          );
        },
      ),
    );
  }
}
