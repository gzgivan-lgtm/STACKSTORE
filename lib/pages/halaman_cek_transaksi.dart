import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';

class CekTransaksiPage extends StatefulWidget {
  const CekTransaksiPage({super.key});

  @override
  State<CekTransaksiPage> createState() => _CekTransaksiPageState();
}

class _CekTransaksiPageState extends State<CekTransaksiPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _hasil = [];
  bool _loading = false;
  bool _sudahCari = false;

  Future<void> _cariInvoice() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _loading = true;
      _sudahCari = false;
    });

    try {
      final semua = await ApiService.ambilTransaksiSaya();
      final filtered = semua.where((t) {
        final id = t['id'].toString();
        final invoiceId = 'FS${id.padLeft(14, '0')}';
        return invoiceId.toLowerCase() == input.toLowerCase() || id == input;
      }).toList();

      setState(() {
        _hasil = filtered;
        _sudahCari = true;
      });
    } catch (e) {
      setState(() {
        _hasil = [];
        _sudahCari = true;
      });
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        title: Text('Cek Transaksi', style: GoogleFonts.rubikMonoOne(color: Colors.white, fontSize: 18)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2D0000), Color(0xFF1A0000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Cek Status Invoice',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rubikMonoOne(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Masukkan nomor invoice untuk melihat detail transaksi kamu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ),

            // Form pencarian
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D0000),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cari detail pembelian kamu disini',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Masukkan nomor Invoice Kamu (Contoh: FSXXXXXXXXXXXXXX)',
                        hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF3D0000),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: const Icon(Icons.add_box_outlined, color: Colors.white54),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _cariInvoice,
                        icon: const Icon(Icons.manage_search, color: Colors.white),
                        label: const Text('Cari Invoice', style: TextStyle(color: Colors.white, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Hasil pencarian
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: Colors.red),
              )
            else if (_sudahCari && _hasil.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Invoice tidak ditemukan.', style: TextStyle(color: Colors.white60)),
              )
            else if (_hasil.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: _hasil.map((t) => _KartuTransaksi(data: t)).toList(),
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _KartuTransaksi extends StatelessWidget {
  final dynamic data;
  const _KartuTransaksi({required this.data});

  @override
  Widget build(BuildContext context) {
    final id = data['id'].toString();
    final invoiceId = 'FS${id.padLeft(14, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D0000),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(invoiceId, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  data['status'] ?? 'sukses',
                  style: const TextStyle(color: Colors.green, fontSize: 11),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 16),
          _baris('Game', data['game'] ?? '-'),
          _baris('Item', data['item'] ?? '-'),
          _baris('Total', 'Rp ${data['total_harga']}'),
          _baris('Metode', data['metode_bayar'] ?? '-'),
          _baris('Tanggal', (data['created_at'] ?? '-').toString().substring(0, 10)),
        ],
      ),
    );
  }

  Widget _baris(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12))),
          const Text(': ', style: TextStyle(color: Colors.white54, fontSize: 12)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 12))),
        ],
      ),
    );
  }
}
