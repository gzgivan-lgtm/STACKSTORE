import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';
import '../halaman_utama.dart';

class HalamanStatusTransaksi extends StatefulWidget {
  final int transaksiId;
  final String namaGame;
  final String item;
  final int totalHarga;
  final String metode;
  final String idGame;
  final int jumlah;

  const HalamanStatusTransaksi({
    super.key,
    required this.transaksiId,
    required this.namaGame,
    required this.item,
    required this.totalHarga,
    required this.metode,
    required this.idGame,
    required this.jumlah,
  });

  @override
  State<HalamanStatusTransaksi> createState() => _HalamanStatusTransaksiState();
}

class _HalamanStatusTransaksiState extends State<HalamanStatusTransaksi> {
  String _status = 'pending';
  Timer? _timer;
  bool _loadingStatus = false;

  // Nomor invoice dari ID transaksi
  String get invoiceId => 'FS${widget.transaksiId.toString().padLeft(14, '0')}';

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

  @override
  void initState() {
    super.initState();
    _cekStatus();
    // Poll status setiap 5 detik
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _cekStatus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _cekStatus() async {
    if (_status == 'sukses' || _status == 'gagal') {
      _timer?.cancel();
      return;
    }
    try {
      setState(() => _loadingStatus = true);
      final data = await ApiService.ambilTransaksiById(widget.transaksiId);
      final status = data['data']?['status'] ?? 'pending';
      if (mounted) setState(() { _status = status; _loadingStatus = false; });
    } catch (e) {
      if (mounted) setState(() => _loadingStatus = false);
    }
  }

  // Step progress berdasarkan metode pembayaran
  List<Map<String, dynamic>> get _steps {
    if (widget.metode == 'QRIS') {
      return [
        {'label': 'Pesanan Dibuat', 'icon': Icons.receipt_long},
        {'label': 'Scan QR', 'icon': Icons.qr_code_scanner},
        {'label': 'Pembayaran Diterima', 'icon': Icons.check_circle},
        {'label': 'Selesai', 'icon': Icons.verified},
      ];
    } else if (['GoPay', 'ShopeePay', 'OVO', 'DANA', 'LinkAja'].contains(widget.metode)) {
      return [
        {'label': 'Pesanan Dibuat', 'icon': Icons.receipt_long},
        {'label': 'Buka Aplikasi', 'icon': Icons.phone_android},
        {'label': 'Pembayaran Diterima', 'icon': Icons.check_circle},
        {'label': 'Selesai', 'icon': Icons.verified},
      ];
    } else if (['BNI', 'Permata', 'BCA', 'Mandiri', 'BSI', 'BRI'].contains(widget.metode)) {
      return [
        {'label': 'Pesanan Dibuat', 'icon': Icons.receipt_long},
        {'label': 'Transfer VA', 'icon': Icons.account_balance},
        {'label': 'Pembayaran Diterima', 'icon': Icons.check_circle},
        {'label': 'Selesai', 'icon': Icons.verified},
      ];
    } else if (['Alfamart', 'Indomaret'].contains(widget.metode)) {
      return [
        {'label': 'Pesanan Dibuat', 'icon': Icons.receipt_long},
        {'label': 'Bayar di ${widget.metode}', 'icon': Icons.store},
        {'label': 'Pembayaran Diterima', 'icon': Icons.check_circle},
        {'label': 'Selesai', 'icon': Icons.verified},
      ];
    } else {
      return [
        {'label': 'Pesanan Dibuat', 'icon': Icons.receipt_long},
        {'label': 'Proses Pembayaran', 'icon': Icons.payment},
        {'label': 'Pembayaran Diterima', 'icon': Icons.check_circle},
        {'label': 'Selesai', 'icon': Icons.verified},
      ];
    }
  }

  int get _stepAktif {
    switch (_status) {
      case 'sukses': return 4;
      case 'gagal': return 1;
      default: return 1;
    }
  }

  Color get _statusColor {
    switch (_status) {
      case 'sukses': return Colors.green;
      case 'gagal': return Colors.red;
      default: return Colors.orange;
    }
  }

  String get _pesanStatus {
    switch (_status) {
      case 'sukses': return 'Pembayaran berhasil. Top up sedang diproses.';
      case 'gagal': return 'Pembayaran gagal. Hubungi admin untuk bantuan.';
      default: return 'Silakan lakukan pembayaran dengan metode yang kamu pilih.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        title: Text('Status Transaksi', style: GoogleFonts.rubikMonoOne(color: Colors.white, fontSize: 16)),
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
              (_) => false,
            ),
            child: const Text('Beranda', style: TextStyle(color: Colors.white70, fontSize: 13)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress steps
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Progress Transaksi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      const Spacer(),
                      if (_loadingStatus)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStepBar(),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _statusColor.withOpacity(0.3)),
                    ),
                    child: Text(_pesanStatus, style: TextStyle(color: _statusColor, fontSize: 12)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Info invoice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Metode Pembayaran', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(widget.metode, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  const Text('Nomor Invoice', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(child: Text(invoiceId, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
                      IconButton(
                        icon: const Icon(Icons.copy, color: Colors.white54, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: invoiceId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Invoice disalin'), backgroundColor: Colors.green, duration: Duration(seconds: 1)),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Status Pembayaran', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (_status == 'sukses' ? Colors.green : Colors.orange).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _status == 'sukses' ? 'PAID' : 'UNPAID',
                            style: TextStyle(color: _status == 'sukses' ? Colors.green : Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ]),
                      const SizedBox(width: 24),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Status Transaksi', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _status.toUpperCase(),
                            style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ]),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Rincian pesanan
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rincian Pesanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  _baris('Game', widget.namaGame),
                  _baris('Item', widget.item),
                  _baris('ID Game', widget.idGame),
                  _baris('Jumlah', '${widget.jumlah}x'),
                  const Divider(color: Colors.white12, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text(formatHarga(widget.totalHarga), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (_status == 'sukses')
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomePage()),
                    (_) => false,
                  ),
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: const Text('Kembali ke Beranda', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBar() {
    final steps = _steps;
    return Row(
      children: List.generate(steps.length, (i) {
        final aktif = i < _stepAktif;
        final sekarang = i == _stepAktif - 1;
        return Expanded(
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: aktif ? (_status == 'gagal' && i > 0 ? Colors.red : Colors.green) : const Color(0xFF1A0000),
                      border: Border.all(
                        color: sekarang ? Colors.red : (aktif ? Colors.green : Colors.white24),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      steps[i]['icon'] as IconData,
                      size: 16,
                      color: aktif ? Colors.white : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 60,
                    child: Text(
                      steps[i]['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: aktif ? Colors.white : Colors.white38, fontSize: 9),
                    ),
                  ),
                ],
              ),
              if (i < steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 20),
                    color: i < _stepAktif - 1 ? Colors.green : Colors.white12,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13))),
          const Text(': ', style: TextStyle(color: Colors.white54)),
          Expanded(child: Text(nilai, style: const TextStyle(color: Colors.white, fontSize: 13))),
        ],
      ),
    );
  }
}
