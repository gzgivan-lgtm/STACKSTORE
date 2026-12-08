import 'package:flutter/material.dart';
import '../services/koneksi_api.dart';
import 'halaman_status_transaksi.dart';

class HalamanPLN extends StatefulWidget {
  const HalamanPLN({super.key});

  @override
  State<HalamanPLN> createState() => _HalamanPLNState();
}

class _HalamanPLNState extends State<HalamanPLN> {
  final nomorMeterController = TextEditingController();
  int? indexDipilih;
  String? metodeDipilih;
  bool _loading = false;

  Map<String, bool> bukaKategori = {
    'E-Wallet': false,
    'Virtual Account': false,
    'Convenience Store': false,
    'Credit Card': false,
  };

  final Map<String, List<String>> kategoriPembayaran = {
    'E-Wallet': ['GoPay', 'ShopeePay', 'OVO', 'DANA', 'LinkAja'],
    'Virtual Account': ['BNI', 'Permata', 'BCA', 'Mandiri', 'BSI', 'BRI'],
    'Convenience Store': ['Alfamart', 'Indomaret'],
    'Credit Card': ['Visa', 'Mastercard'],
  };

  final List<Map<String, dynamic>> listToken = [
    {'nominal': 'Token 20.000', 'harga': 22500},
    {'nominal': 'Token 50.000', 'harga': 52500},
    {'nominal': 'Token 100.000', 'harga': 103000},
    {'nominal': 'Token 200.000', 'harga': 205000},
    {'nominal': 'Token 500.000', 'harga': 510000},
    {'nominal': 'Token 1.000.000', 'harga': 1020000},
  ];

  @override
  void dispose() {
    nomorMeterController.dispose();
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

  void pesan() async {
    if (nomorMeterController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Masukkan nomor meter/ID pelanggan dulu!')),
      );
      return;
    }
    if (indexDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Pilih nominal token dulu!')),
      );
      return;
    }
    if (metodeDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text('Pilih metode pembayaran dulu!')),
      );
      return;
    }

    final item = listToken[indexDipilih!];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D0000),
        title: const Text('Konfirmasi Pembelian Token', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _baris('Layanan', 'PLN Token Listrik'),
            _baris('No. Meter', nomorMeterController.text.trim()),
            _baris('Nominal', item['nominal']),
            _baris('Harga', formatHarga(item['harga'])),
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
            child: const Text('Beli Sekarang', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _prosesTransaksi(Map<String, dynamic> item) async {
    setState(() => _loading = true);
    try {
      final hasil = await ApiService.buatTransaksi(
        game: 'PLN',
        item: item['nominal'],
        jumlah: 1,
        totalHarga: item['harga'],
        metodeBayar: metodeDipilih!,
        idGame: nomorMeterController.text.trim(),
      );
      if (hasil['status'] == 201 && mounted) {
        final transaksiId = hasil['id'] as int? ?? 0;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanStatusTransaksi(
              transaksiId: transaksiId,
              namaGame: 'PLN Token Listrik',
              item: item['nominal'],
              totalHarga: item['harga'],
              metode: metodeDipilih!,
              idGame: nomorMeterController.text.trim(),
              jumlah: 1,
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Colors.red, content: Text('Gagal. Pastikan kamu sudah login.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Colors.red, content: Text('Gagal. Pastikan kamu sudah login.')),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13))),
        const Text(': ', style: TextStyle(color: Colors.white54)),
        Expanded(child: Text(nilai, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('Token PLN', style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header PLN
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset('assets/img/pln.png', width: 80, height: 80, fit: BoxFit.cover),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('PLN TOKEN LISTRIK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 4),
                  Text('PT PLN (Persero)', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  SizedBox(height: 8),
                  Text('Token langsung dikirim via SMS/email', style: TextStyle(color: Colors.white38, fontSize: 11)),
                ]),
              ]),
            ),

            const SizedBox(height: 16),

            // Step 1 - Nomor Meter
            _stepHeader('1', 'Masukkan Nomor Meter / ID Pelanggan'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Nomor Meter / ID Pelanggan', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: nomorMeterController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Contoh: 530000000000',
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
                  Flexible(child: Text('Pastikan nomor meter yang dimasukkan sudah benar.', style: TextStyle(color: Colors.red, fontSize: 11))),
                ]),
              ]),
            ),

            const SizedBox(height: 16),

            // Step 2 - Pilih Nominal Token
            _stepHeader('2', 'Pilih Nominal Token'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: listToken.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.4,
                ),
                itemBuilder: (ctx, i) {
                  final token = listToken[i];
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
                        Text(token['nominal'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(formatHarga(token['harga']), style: const TextStyle(color: Colors.red, fontSize: 11)),
                      ]),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Step 3 - Pilih Pembayaran
            _stepHeader('3', 'Pilih Pembayaran'),
            const SizedBox(height: 10),

            // QRIS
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
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: const Color(0xFF1A0000), borderRadius: BorderRadius.circular(8)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset('assets/img/qris_logo.png', fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                    Text('QRIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    Text('QR Code Standar Pembayaran Nasional', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  ])),
                  const Text('Min. Rp 100', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
              ),
            ),

            ...kategoriPembayaran.entries.map((entry) {
              final kategori = entry.key;
              final metodes = entry.value;
              final terbuka = bukaKategori[kategori] ?? false;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10)),
                child: Column(children: [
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
                  if (terbuka)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: metodes.map((m) {
                          final dipilih = metodeDipilih == m;
                          return GestureDetector(
                            onTap: () => setState(() => metodeDipilih = m),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: dipilih ? Colors.red.withValues(alpha: 0.2) : const Color(0xFF1A0000),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: dipilih ? Colors.red : Colors.white12),
                              ),
                              child: Text(m, style: TextStyle(color: dipilih ? Colors.white : Colors.white70, fontSize: 12, fontWeight: dipilih ? FontWeight.bold : FontWeight.normal)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ]),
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

            const SizedBox(height: 16),

            // Ringkasan
            if (indexDipilih != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFF2D0000), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(listToken[indexDipilih!]['nominal'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Divider(color: Colors.white12),
                  Text('Total: ${formatHarga(listToken[indexDipilih!]['harga'])}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                ]),
              ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : pesan,
                icon: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.bolt, color: Colors.white, size: 18),
                label: Text(_loading ? 'Memproses...' : 'Beli Token Sekarang', style: const TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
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
      Expanded(child: Text(judul, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
    ]);
  }
}
