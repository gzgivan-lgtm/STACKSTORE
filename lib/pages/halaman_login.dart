import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/koneksi_api.dart';
import '../halaman_utama.dart';
import 'halaman_daftar.dart';
import 'halaman_lupa_password.dart';
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() {
    return _LoginPageState();
  }
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool tampilPassword = false;
  bool sedangLoading = false;
  String pesanError = '';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void prosesLogin() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        pesanError = 'Email dan password wajib diisi';
      });
      return;
    }

    setState(() {
      sedangLoading = true;
      pesanError = '';
    });

    try {
      // Kirim data login ke API
      Map<String, dynamic> hasil = await ApiService.login(email, password);
      int statusCode = hasil['status'];
      Map<String, dynamic> data = hasil['data'];

      if (statusCode == 200) {
        if (mounted) {
          // Jika admin, arahkan ke dashboard admin
          final role = data['user']['role'] ?? 'user';
          final halaman = role == 'admin' ? const AdminDashboard() : const HomePage();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => halaman),
            (route) => false,
          );
        }
      } else {
        setState(() {
          pesanError = data['message'] ?? 'Login gagal';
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
        title: const Text('Masuk', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),

            // Logo
            Text(
              'StackStore',
              style: GoogleFonts.rubikMonoOne(color: Colors.red, fontSize: 28),
            ),
            const SizedBox(height: 8),
            const Text(
              'Masuk ke akun kamu',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),

            const SizedBox(height: 40),

            // Tampilkan pesan error jika ada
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

            // Label Email
            const Text(
              'Email',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 6),

            // Input Email
            TextField(
              controller: emailController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Masukkan email kamu',
                hintStyle: const TextStyle(color: Colors.white24),
                prefixIcon: const Icon(Icons.email_outlined, color: Colors.white38),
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
              ),
            ),

            const SizedBox(height: 20),

            // Label Password
            const Text(
              'Password',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 6),

            // Input Password
            TextField(
              controller: passwordController,
              obscureText: !tampilPassword,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Masukkan password',
                hintStyle: const TextStyle(color: Colors.white24),
                prefixIcon: const Icon(Icons.lock_outline, color: Colors.white38),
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
              ),
            ),

            const SizedBox(height: 10),

            // Link lupa password
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) {
                    return const ForgotPasswordPage();
                  }));
                },
                child: const Text(
                  'Lupa password?',
                  style: TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Tombol Masuk
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: sedangLoading ? null : prosesLogin,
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
                        'Masuk',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Link ke halaman daftar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Belum punya akun? ',
                  style: TextStyle(color: Colors.white60),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) {
                      return const RegisterPage();
                    }));
                  },
                  child: const Text(
                    'Daftar',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
