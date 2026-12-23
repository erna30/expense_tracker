import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';
import '../utils/format.dart';
import 'form_transaksi_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  void _bukaForm(BuildContext context, [Transaksi? t]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormTransaksiScreen(transaksi: t)),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Kamu akan keluar dari akun ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin == true) {
      await FirebaseAuth.instance.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransaksiProvider>();
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Keuangan'),
        actions: [
          IconButton(
            tooltip: 'Keluar ($email)',
            icon: const Icon(Icons.logout),
            onPressed: () => _keluar(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _KartuSaldo(
            saldo: p.saldo,
            pemasukan: p.totalPemasukan,
            pengeluaran: p.totalPengeluaran,
          ),
          if (p.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Gagal memuat atau menyimpan data: ${p.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: p.memuat
                ? const Center(child: CircularProgressIndicator())
                : p.daftar.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada transaksi.\nTekan tombol + untuk menambah.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: p.daftar.length,
                        itemBuilder: (context, i) {
                          final t = p.daftar[i];
                          return Dismissible(
                            key: ValueKey(t.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete,
                                  color: Colors.white),
                            ),
                            onDismissed: (_) => p.hapus(t.id),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: t.isPemasukan
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                child: Icon(
                                  t.isPemasukan
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: t.isPemasukan
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              title: Text(t.judul),
                              subtitle: Text(
                                  '${t.kategori} • ${formatTanggal(t.tanggal)}'),
                              trailing: Text(
                                '${t.isPemasukan ? '+' : '-'}${formatRupiah(t.jumlah)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: t.isPemasukan
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              onTap: () => _bukaForm(context, t),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}

class _KartuSaldo extends StatelessWidget {
  final double saldo;
  final double pemasukan;
  final double pengeluaran;

  const _KartuSaldo({
    required this.saldo,
    required this.pemasukan,
    required this.pengeluaran,
  });

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: warna.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo', style: TextStyle(color: warna.onPrimaryContainer)),
          const SizedBox(height: 4),
          Text(
            formatRupiah(saldo),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: warna.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Ringkasan(
                  label: 'Pemasukan',
                  nilai: pemasukan,
                  ikon: Icons.arrow_downward,
                  warna: Colors.green.shade700,
                ),
              ),
              Expanded(
                child: _Ringkasan(
                  label: 'Pengeluaran',
                  nilai: pengeluaran,
                  ikon: Icons.arrow_upward,
                  warna: Colors.red.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  final String label;
  final double nilai;
  final IconData ikon;
  final Color warna;

  const _Ringkasan({
    required this.label,
    required this.nilai,
    required this.ikon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, color: warna, size: 20),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(
                formatRupiah(nilai),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}