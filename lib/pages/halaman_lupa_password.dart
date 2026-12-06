import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() {
    return _ForgotPasswordPageState();
  }
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  TextEditingController emailController = TextEditingController();

  // Variabel untuk menandai apakah email sudah dikirim
  bool sudahDikirim = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void kirimEmail() {
    // Validasi email tidak boleh kosong
    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Email wajib diisi'),
        ),
      );
      return;
    }

    // Tandai sudah dikirim agar tampilan berubah
    setState(() {
      sudahDikirim = true;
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
        title: const Text('Lupa Password', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            Text(
              'StackStore',
              style: GoogleFonts.rubikMonoOne(color: Colors.red, fontSize: 24),
            ),
            const SizedBox(height: 8),
            const Text(
              'Masukkan email kamu. Kami akan kirimkan link untuk reset password.',
              style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
            ),

            const SizedBox(height: 40),

            // Tampilkan notifikasi sukses jika sudah dikirim
            if (sudahDikirim)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D0000),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green, width: 1),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Link reset password sudah dikirim! Cek email kamu.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            // Label Email
            const Text('Email', style: TextStyle(color: Colors.white70, fontSize: 13)),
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

            const SizedBox(height: 30),

            // Tombol Kirim
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: kirimEmail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Kirim Link Reset',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Link kembali ke login
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  '← Kembali ke halaman masuk',
                  style: TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
