import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaksi_provider.dart';
import 'screens/beranda_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TransaksiProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      home: const BerandaScreen(),
    );
  }
}
