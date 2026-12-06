import 'package:flutter/material.dart';
import '../services/koneksi_api.dart';

class AdminTransaksi extends StatefulWidget {
  const AdminTransaksi({super.key});
  @override
  State<AdminTransaksi> createState() => _AdminTransaksiState();
}

class _AdminTransaksiState extends State<AdminTransaksi> {
  List<dynamic> list = [];
  bool loading = true;

  @override
  void initState() { super.initState(); muat(); }

  void muat() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.ambilSemuaTransaksi();
      setState(() { list = data; loading = false; });
    } catch (e) { setState(() => loading = false); }
  }

  String formatTanggal(String? raw) {
    if (raw == null) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) { return raw; }
  }

  String formatRp(dynamic angka) {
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

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(children: [
                  const Text('Semua Transaksi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  const Spacer(),
                  Text('${list.length} transaksi', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(width: 10),
                  IconButton(icon: const Icon(Icons.refresh, color: Colors.white54), onPressed: muat),
                ]),
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('Belum ada transaksi.', style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: list.length,
                        itemBuilder: (ctx, i) {
                          final t = list[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(10)),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text('${t['game']} — ${t['item']}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: t['status'] == 'sukses' ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(t['status'] ?? '-',
                                      style: TextStyle(color: t['status'] == 'sukses' ? Colors.green : Colors.red, fontSize: 11)),
                                ),
                              ]),
                              const SizedBox(height: 4),
                              Text('User: ${t['nama_user'] ?? 'Unknown'} (${t['email_user'] ?? '-'})',
                                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              Text('ID Game: ${t['id_game'] ?? '-'} | Jumlah: ${t['jumlah']} | ${formatRp(t['total_harga'])}',
                                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
                              Text('Bayar: ${t['metode_bayar'] ?? '-'} | ${formatTanggal(t['created_at'])}',
                                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
                            ]),
                          );
                        },
                      ),
              ),
            ],
          );
  }
}
