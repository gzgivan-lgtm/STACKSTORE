import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0D0000),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset('assets/img/banner-stack.png', width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 16),
          Text('StackStore', style: GoogleFonts.rubikMonoOne(color: Colors.red, fontSize: 20)),
          const SizedBox(height: 10),
          const Text(
            'StackStore adalah platform top up game untuk berbagai game populer. Tersedia layanan transaksi online dengan berbagai metode pembayaran.',
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          const Text('Legalitas & Keamanan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          _footerRow(const Icon(Icons.verified_user, color: Colors.green, size: 14), 'Transaksi aman dan terenkripsi'),
          const SizedBox(height: 6),
          _footerRow(const Icon(Icons.email, color: Colors.white54, size: 14), 'support@stackstore.com'),
          const SizedBox(height: 6),
          _footerRow(Image.asset('assets/img/wa.png', width: 16, height: 16), 'WhatsApp tersedia di jam kerja'),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 10),
          const Center(
            child: Text('© 2026 STACKORA. All Rights Reserved.',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _footerRow(Widget icon, String text) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ],
    );
  }
}
