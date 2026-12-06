import 'package:flutter/material.dart';
import '../services/koneksi_api.dart';

class AdminUsers extends StatefulWidget {
  const AdminUsers({super.key});
  @override
  State<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsers> {
  List<dynamic> list = [];
  bool loading = true;

  @override
  void initState() { super.initState(); muat(); }

  void muat() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.ambilSemuaUser();
      setState(() { list = data; loading = false; });
    } catch (e) { setState(() => loading = false); }
  }

  String formatTanggal(String? raw) {
    if (raw == null) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) { return raw; }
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
                  const Text('Daftar User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  const Spacer(),
                  Text('${list.length} akun', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(width: 10),
                  IconButton(icon: const Icon(Icons.refresh, color: Colors.white54), onPressed: muat),
                ]),
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('Belum ada user.', style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: list.length,
                        itemBuilder: (ctx, i) {
                          final u = list[i];
                          final isAdmin = u['role'] == 'admin';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(10)),
                            child: Row(children: [
                              CircleAvatar(
                                backgroundColor: isAdmin ? Colors.red.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.2),
                                child: Icon(isAdmin ? Icons.admin_panel_settings : Icons.person,
                                    color: isAdmin ? Colors.red : Colors.blue, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(u['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                Text(u['email'], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                Text('Daftar: ${formatTanggal(u['created_at'])}',
                                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              ])),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isAdmin ? Colors.red.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(u['role'],
                                    style: TextStyle(color: isAdmin ? Colors.red : Colors.blue, fontSize: 11)),
                              ),
                            ]),
                          );
                        },
                      ),
              ),
            ],
          );
  }
}
