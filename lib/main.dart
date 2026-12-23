import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/transaksi_provider.dart';
import 'screens/beranda_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  // Wajib sebelum memanggil kode async di main()
  WidgetsFlutterBinding.ensureInitialized();

  // Menghubungkan aplikasi ke project Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget _bangunApp(Widget home) {
    return MaterialApp(
      title: 'Catatan Keuangan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: home,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Memantau status login: otomatis berubah saat login atau logout
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _bangunApp(
            const Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        final user = snapshot.data;

        // Belum login -> halaman login
        if (user == null) {
          return _bangunApp(const LoginScreen());
        }

        // Sudah login -> beranda. Provider diletakkan DI ATAS MaterialApp
        // supaya halaman yang dibuka lewat Navigator (form tambah/edit)
        // tetap bisa mengaksesnya. key per user memastikan data tidak
        // tercampur saat berganti akun.
        return ChangeNotifierProvider<TransaksiProvider>(
          key: ValueKey(user.uid),
          create: (_) => TransaksiProvider(user.uid),
          child: _bangunApp(const BerandaScreen()),
        );
      },
    );
  }
}