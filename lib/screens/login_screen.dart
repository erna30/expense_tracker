import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman masuk dan daftar akun (email dan kata sandi).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  bool _modeDaftar = false;
  bool _memproses = false;
  bool _sembunyikanPass = true;
  String? _pesanError;

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  String _terjemahkan(String kode) {
    switch (kode) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Login email belum diaktifkan di Firebase Console.';
      default:
        return 'Terjadi kesalahan ($kode).';
    }
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _memproses = true;
      _pesanError = null;
    });

    final email = _emailC.text.trim();
    final pass = _passC.text;

    try {
      if (_modeDaftar) {
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: pass);
      } else {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: pass);
      }
      // Jika berhasil, tampilan berpindah otomatis ke beranda.
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _pesanError = _terjemahkan(e.code));
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.account_balance_wallet,
                        size: 64, color: warna.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Catatan Keuangan',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _modeDaftar ? 'Buat akun baru' : 'Masuk ke akunmu',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _emailC,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!v.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passC,
                      obscureText: _sembunyikanPass,
                      decoration: InputDecoration(
                        labelText: 'Kata sandi',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_sembunyikanPass
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () => setState(
                              () => _sembunyikanPass = !_sembunyikanPass),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi wajib diisi';
                        }
                        if (_modeDaftar && v.length < 6) {
                          return 'Minimal 6 karakter';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _kirim(),
                    ),
                    if (_pesanError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _pesanError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: warna.error),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _memproses ? null : _kirim,
                      child: _memproses
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _memproses
                          ? null
                          : () => setState(() {
                                _modeDaftar = !_modeDaftar;
                                _pesanError = null;
                              }),
                      child: Text(_modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}