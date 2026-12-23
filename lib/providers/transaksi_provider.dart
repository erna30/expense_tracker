import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/transaksi.dart';

/// Menyimpan transaksi milik satu pengguna di Cloud Firestore.
/// Lokasi data: users/{uid}/transaksi/{idTransaksi}
/// Perubahan di database otomatis memperbarui tampilan (realtime).
class TransaksiProvider extends ChangeNotifier {
  final String uid;
  late final CollectionReference<Map<String, dynamic>> _koleksi;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _langganan;

  List<Transaksi> _daftar = [];
  bool _memuat = true;
  String? _error;

  TransaksiProvider(this.uid) {
    _koleksi = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transaksi');

    _langganan = _koleksi.snapshots().listen(
      (snapshot) {
        _daftar = snapshot.docs
            .map((doc) => Transaksi.fromJson(doc.data()))
            .toList();
        _memuat = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        _memuat = false;
        notifyListeners();
      },
    );
  }

  bool get memuat => _memuat;
  String? get error => _error;

  List<Transaksi> get daftar {
    final salinan = [..._daftar];
    salinan.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return List.unmodifiable(salinan);
  }

  double get totalPemasukan => _daftar
      .where((t) => t.isPemasukan)
      .fold(0.0, (jumlah, t) => jumlah + t.jumlah);

  double get totalPengeluaran => _daftar
      .where((t) => !t.isPemasukan)
      .fold(0.0, (jumlah, t) => jumlah + t.jumlah);

  double get saldo => totalPemasukan - totalPengeluaran;

  /// Total pengeluaran per kategori (untuk grafik nanti).
  Map<String, double> get pengeluaranPerKategori {
    final hasil = <String, double>{};
    for (final t in _daftar.where((t) => !t.isPemasukan)) {
      hasil[t.kategori] = (hasil[t.kategori] ?? 0) + t.jumlah;
    }
    return hasil;
  }

  Future<void> _tulis(Future<void> Function() aksi) async {
    try {
      await aksi();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void tambah(Transaksi t) {
    _tulis(() => _koleksi.doc(t.id).set(t.toJson()));
  }

  void ubah(Transaksi baru) {
    _tulis(() => _koleksi.doc(baru.id).set(baru.toJson()));
  }

  void hapus(String id) {
    // Hapus dari daftar lokal lebih dulu (langsung, tanpa menunggu server)
    // supaya animasi geser-untuk-hapus tidak error.
    _daftar.removeWhere((t) => t.id == id);
    notifyListeners();
    _tulis(() => _koleksi.doc(id).delete());
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }
}