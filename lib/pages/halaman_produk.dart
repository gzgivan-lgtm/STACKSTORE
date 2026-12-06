import 'package:flutter/material.dart';
import '../services/koneksi_api.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() {
    return _ProductsPageState();
  }
}

class _ProductsPageState extends State<ProductsPage> {
  // Variabel untuk menyimpan daftar produk dari API
  List<dynamic> listProduk = [];
  bool sedangLoading = true;
  String pesanError = '';

  // initState dipanggil otomatis saat halaman pertama kali dibuka
  @override
  void initState() {
    super.initState();
    muatProduk(); // langsung ambil data dari API
  }

  // Fungsi READ - ambil semua produk dari API
  void muatProduk() async {
    setState(() {
      sedangLoading = true;
      pesanError = '';
    });

    try {
      List<dynamic> data = await ApiService.ambilProduk();
      setState(() {
        listProduk = data;
      });
    } catch (e) {
      setState(() {
        pesanError = 'Gagal memuat data. Pastikan backend berjalan.';
      });
    }

    setState(() {
      sedangLoading = false;
    });
  }

  // Fungsi untuk menampilkan form tambah/edit produk
  // Parameter product diisi jika mode edit, kosong jika mode tambah
  void tampilkanForm({Map<String, dynamic>? product}) {
    // Controller untuk input field di dalam form
    TextEditingController gameCtrl = TextEditingController(
      text: product != null ? product['game'] : '',
    );
    TextEditingController itemCtrl = TextEditingController(
      text: product != null ? product['item'] : '',
    );
    TextEditingController hargaCtrl = TextEditingController(
      text: product != null ? product['harga'].toString() : '',
    );
    TextEditingController stokCtrl = TextEditingController(
      text: product != null ? product['stok'].toString() : '0',
    );

    bool loadingForm = false;
    String errorForm = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF2D0000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateForm) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul form
                  Text(
                    product == null ? 'Tambah Produk' : 'Edit Produk',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pesan error di dalam form
                  if (errorForm.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        errorForm,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),

                  // Input fields
                  _buatField('Nama Game', gameCtrl),
                  const SizedBox(height: 12),
                  _buatField('Nama Item', itemCtrl),
                  const SizedBox(height: 12),
                  _buatField('Harga', hargaCtrl, angka: true),
                  const SizedBox(height: 12),
                  _buatField('Stok', stokCtrl, angka: true),
                  const SizedBox(height: 20),

                  // Tombol simpan
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: loadingForm
                          ? null
                          : () async {
                              // Validasi field tidak boleh kosong
                              if (gameCtrl.text.isEmpty ||
                                  itemCtrl.text.isEmpty ||
                                  hargaCtrl.text.isEmpty) {
                                setStateForm(() {
                                  errorForm = 'Game, item, dan harga wajib diisi';
                                });
                                return;
                              }

                              setStateForm(() {
                                loadingForm = true;
                              });

                              try {
                                int harga = int.tryParse(hargaCtrl.text) ?? 0;
                                int stok = int.tryParse(stokCtrl.text) ?? 0;

                                if (product == null) {
                                  // CREATE - tambah produk baru
                                  await ApiService.tambahProduk(
                                    gameCtrl.text,
                                    itemCtrl.text,
                                    harga,
                                    stok,
                                  );
                                } else {
                                  // UPDATE - edit produk yang ada
                                  await ApiService.editProduk(
                                    product['id'],
                                    gameCtrl.text,
                                    itemCtrl.text,
                                    harga,
                                    stok,
                                  );
                                }

                                // Tutup form dan refresh data
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                }
                                muatProduk();
                              } catch (e) {
                                setStateForm(() {
                                  loadingForm = false;
                                  errorForm = 'Gagal menyimpan data';
                                });
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: loadingForm
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              product == null ? 'Tambah' : 'Simpan',
                              style: const TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Fungsi DELETE - hapus produk
  void hapusProduk(int id, String namaProduk) async {
    // Tampilkan dialog konfirmasi sebelum hapus
    bool? konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2D0000),
          title: const Text('Hapus Produk', style: TextStyle(color: Colors.white)),
          content: Text(
            'Yakin ingin menghapus "$namaProduk"?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
              },
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    // Jika user pilih Hapus
    if (konfirmasi == true) {
      await ApiService.hapusProduk(id);
      muatProduk(); // refresh data setelah hapus
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D0000),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Kelola Produk', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: muatProduk,
          ),
        ],
      ),
      // Tombol tambah produk (floating button di pojok kanan bawah)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () {
          tampilkanForm(); // buka form tambah produk
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _buatIsiHalaman(),
    );
  }

  // Fungsi untuk menentukan apa yang ditampilkan di body
  Widget _buatIsiHalaman() {
    // Tampilkan loading jika sedang ambil data
    if (sedangLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.red),
      );
    }

    // Tampilkan pesan error jika gagal
    if (pesanError.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              pesanError,
              style: const TextStyle(color: Colors.white60),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: muatProduk,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    // Tampilkan pesan jika belum ada produk
    if (listProduk.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada produk.\nTekan tombol + untuk menambah.',
          style: TextStyle(color: Colors.white60),
          textAlign: TextAlign.center,
        ),
      );
    }

    // Tampilkan daftar produk
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: listProduk.length,
      itemBuilder: (ctx, index) {
        Map<String, dynamic> produk = listProduk[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF2D0000),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Info produk
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produk['game'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      produk['item'],
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    Text(
                      'Rp ${produk['harga']}  •  Stok: ${produk['stok']}',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Tombol edit
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white54, size: 20),
                onPressed: () {
                  tampilkanForm(product: produk);
                },
              ),
              // Tombol hapus
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () {
                  hapusProduk(produk['id'], produk['item']);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi pembantu untuk membuat input field di dalam form
  Widget _buatField(String label, TextEditingController ctrl, {bool angka = false}) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      keyboardType: angka ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF1A0000),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
