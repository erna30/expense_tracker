import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';

const kategoriPengeluaran = [
  'Makanan',
  'Transportasi',
  'Belanja',
  'Tagihan',
  'Hiburan',
  'Lainnya',
];
const kategoriPemasukan = ['Gaji', 'Bonus', 'Usaha', 'Lainnya'];

/// Halaman tambah/edit transaksi. Jika [transaksi] diisi, berarti mode edit.
class FormTransaksiScreen extends StatefulWidget {
  final Transaksi? transaksi;
  const FormTransaksiScreen({super.key, this.transaksi});

  @override
  State<FormTransaksiScreen> createState() => _FormTransaksiScreenState();
}

class _FormTransaksiScreenState extends State<FormTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulC;
  late final TextEditingController _jumlahC;
  late bool _isPemasukan;
  late String _kategori;
  late DateTime _tanggal;

  bool get _modeEdit => widget.transaksi != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaksi;
    _judulC = TextEditingController(text: t?.judul ?? '');
    _jumlahC = TextEditingController(
      text: t == null ? '' : t.jumlah.round().toString(),
    );
    _isPemasukan = t?.isPemasukan ?? false;
    _kategori = t?.kategori ?? kategoriPengeluaran.first;
    _tanggal = t?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _judulC.dispose();
    _jumlahC.dispose();
    super.dispose();
  }

  List<String> get _daftarKategori =>
      _isPemasukan ? kategoriPemasukan : kategoriPengeluaran;

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final data = Transaksi(
      id: widget.transaksi?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      judul: _judulC.text.trim(),
      jumlah: double.parse(_jumlahC.text),
      kategori: _kategori,
      isPemasukan: _isPemasukan,
      tanggal: _tanggal,
    );

    final provider = context.read<TransaksiProvider>();
    _modeEdit ? provider.ubah(data) : provider.tambah(data);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeEdit ? 'Edit Transaksi' : 'Tambah Transaksi'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Pengeluaran'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Pemasukan'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_isPemasukan},
                onSelectionChanged: (s) => setState(() {
                  _isPemasukan = s.first;
                  _kategori = _daftarKategori.first;
                }),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _judulC,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _jumlahC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Jumlah wajib diisi';
                  final angka = double.tryParse(v);
                  if (angka == null || angka <= 0) {
                    return 'Masukkan angka yang lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _daftarKategori
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _kategori = v!),
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  '${_tanggal.day}/${_tanggal.month}/${_tanggal.year}',
                ),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pilihTanggal,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save),
                label: Text(_modeEdit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
