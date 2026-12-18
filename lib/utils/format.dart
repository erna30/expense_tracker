/// Format angka ke Rupiah, contoh: 1500000 -> "Rp 1.500.000"
String formatRupiah(double angka) {
  final negatif = angka < 0;
  final digit = angka.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digit.length; i++) {
    if (i > 0 && (digit.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digit[i]);
  }
  return '${negatif ? '-' : ''}Rp $buffer';
}

/// Format tanggal, contoh: "5 Des 2026"
String formatTanggal(DateTime d) {
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${d.day} ${bulan[d.month - 1]} ${d.year}';
}
