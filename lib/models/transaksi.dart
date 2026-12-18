class Transaksi {
  final String id;
  final String judul;
  final double jumlah;
  final String kategori;
  final bool isPemasukan;
  final DateTime tanggal;

  Transaksi({
    required this.id,
    required this.judul,
    required this.jumlah,
    required this.kategori,
    required this.isPemasukan,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'jumlah': jumlah,
        'kategori': kategori,
        'isPemasukan': isPemasukan,
        'tanggal': tanggal.toIso8601String(),
      };

  factory Transaksi.fromJson(Map<String, dynamic> json) => Transaksi(
        id: json['id'] as String,
        judul: json['judul'] as String,
        jumlah: (json['jumlah'] as num).toDouble(),
        kategori: json['kategori'] as String,
        isPemasukan: json['isPemasukan'] as bool,
        tanggal: DateTime.parse(json['tanggal'] as String),
      );
}
