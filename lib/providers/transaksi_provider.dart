import 'package:flutter/foundation.dart';
import '../models/transaksi.dart';

/// Menyimpan semua transaksi di memori dan memberi tahu UI saat ada perubahan.
/// Di hari ke-2, bagian penyimpanan akan diganti ke Firebase tanpa mengubah UI.
class TransaksiProvider extends ChangeNotifier {
  final List<Transaksi> _daftar = [];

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

  /// Total pengeluaran dikelompokkan per kategori (untuk grafik nanti).
  Map<String, double> get pengeluaranPerKategori {
    final hasil = <String, double>{};
    for (final t in _daftar.where((t) => !t.isPemasukan)) {
      hasil[t.kategori] = (hasil[t.kategori] ?? 0) + t.jumlah;
    }
    return hasil;
  }

  void tambah(Transaksi t) {
    _daftar.add(t);
    notifyListeners();
  }

  void ubah(Transaksi baru) {
    final i = _daftar.indexWhere((t) => t.id == baru.id);
    if (i == -1) return;
    _daftar[i] = baru;
    notifyListeners();
  }

  void hapus(String id) {
    _daftar.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
