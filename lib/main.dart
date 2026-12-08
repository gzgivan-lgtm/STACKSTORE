import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'halaman_utama.dart';
import 'data/bahasa.dart';
import 'data/bahasa_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF2D0000),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1A0000),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: bahasaNotifier,
      builder: (context, _, __) {
        return MaterialApp(
          title: 'StackStore | Topup Terpercaya Seindonesia',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.red,
            scaffoldBackgroundColor: const Color(0xFF1A0000),
            textTheme: GoogleFonts.poppinsTextTheme(),
            useMaterial3: false,
          ),
          home: const HomePage(),
        );
      },
    );
  }
}
