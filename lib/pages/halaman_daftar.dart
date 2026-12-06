import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';
import 'halaman_login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() {
    return _RegisterPageState();
  }
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController namaController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController konfirmasiController = TextEditingController();

  bool tampilPassword = false;
  bool tampilKonfirmasi = false;
  bool sedangLoading = false;
  String pesanError = '';

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    konfirmasiController.dispose();
    super.dispose();
  }

  void prosesRegister() async {
    String nama = namaController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String konfirmasi = konfirmasiController.text.trim();

    // Validasi semua field harus diisi
    if (nama.isEmpty || email.isEmpty || password.isEmpty || konfirmasi.isEmpty) {
      setState(() {
        pesanError = 'Semua field wajib diisi';
      });
      return;
    }

    // Validasi password harus sama
    if (password != konfirmasi) {
      setState(() {
        pesanError = 'Password dan konfirmasi password tidak sama';
      });
      return;
    }

    setState(() {
      sedangLoading = true;
      pesanError = '';
    });

    try {
      Map<String, dynamic> hasil = await ApiService.register(nama, email, password);
      int statusCode = hasil['status'];
      Map<String, dynamic> data = hasil['data'];
      if (statusCode == 201) {
        // Ini buat ngasih tau kalo register berhasil
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text('Registrasi berhasil! Silakan login.'),
            ),
          );
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
            return const LoginPage();
          }));
        }
      } else {
        // Register gagal
        setState(() {
          pesanError = data['message'] ?? 'Registrasi gagal';
        });
      }
    } catch (e) {
      setState(() {
        pesanError = 'Tidak bisa konek ke server. Pastikan backend berjalan.';
      });
    }

    setState(() {
      sedangLoading = false;
    });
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
        title: const Text('Daftar', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),

            Text(
              'StackStore',
              style: GoogleFonts.rubikMonoOne(color: Colors.red, fontSize: 28),
            ),
            const SizedBox(height: 8),
            const Text(
              'Buat akun baru',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),

            const SizedBox(height: 40),

            // Pesan error
            if (pesanError.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
                ),
                child: Text(
                  pesanError,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),

            // Input Nama
            const Text('Nama Lengkap', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: namaController,
              style: const TextStyle(color: Colors.white),
              decoration: _buatInputDecor('Masukkan nama lengkap', Icons.person_outline),
            ),

            const SizedBox(height: 20),

            // Input Email
            const Text('Email', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: emailController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.emailAddress,
              decoration: _buatInputDecor('Masukkan email kamu', Icons.email_outlined),
            ),

            const SizedBox(height: 20),

            // Input Password
            const Text('Password', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: passwordController,
              obscureText: !tampilPassword,
              style: const TextStyle(color: Colors.white),
              decoration: _buatInputDecor('Buat password', Icons.lock_outline).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    tampilPassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white38,
                  ),
                  onPressed: () {
                    setState(() {
                      tampilPassword = !tampilPassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Input Konfirmasi Password
            const Text('Konfirmasi Password', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: konfirmasiController,
              obscureText: !tampilKonfirmasi,
              style: const TextStyle(color: Colors.white),
              decoration: _buatInputDecor('Ulangi password', Icons.lock_outline).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    tampilKonfirmasi ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white38,
                  ),
                  onPressed: () {
                    setState(() {
                      tampilKonfirmasi = !tampilKonfirmasi;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Tombol Daftar
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: sedangLoading ? null : prosesRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: sedangLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Daftar',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Link ke halaman login
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Sudah punya akun? ', style: TextStyle(color: Colors.white60)),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
                      return const LoginPage();
                    }));
                  },
                  child: const Text(
                    'Masuk',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Fungsi pembantu untuk membuat style input field
  InputDecoration _buatInputDecor(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24),
      prefixIcon: Icon(icon, color: Colors.white38),
      filled: true,
      fillColor: const Color(0xFF2D0000),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
