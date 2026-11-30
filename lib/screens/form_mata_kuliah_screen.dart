import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/mata_kuliah.dart';

class FormMataKuliahScreen extends StatefulWidget {
  final MataKuliah? mataKuliahEdit;

  const FormMataKuliahScreen({
    super.key,
    this.mataKuliahEdit,
  });

  @override
  State<FormMataKuliahScreen> createState() =>
      _FormMataKuliahScreenState();
}

class _FormMataKuliahScreenState extends State<FormMataKuliahScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _sksCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();
  final _dosenCtrl = TextEditingController();

  bool get _isEdit => widget.mataKuliahEdit != null;

  @override
  void initState() {
    super.initState();

    if (_isEdit) {
      final mk = widget.mataKuliahEdit!;
      _kodeCtrl.text = mk.kode;
      _namaCtrl.text = mk.namaMk;
      _sksCtrl.text = mk.sks.toString();
      _semesterCtrl.text = mk.semester.toString();
      _dosenCtrl.text = mk.dosenPengampu;
    }
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    _sksCtrl.dispose();
    _semesterCtrl.dispose();
    _dosenCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final hasil = MataKuliah(
      id: _isEdit
          ? widget.mataKuliahEdit!.id
          : 'MK${DateTime.now().millisecondsSinceEpoch}',
      kode: _kodeCtrl.text.trim(),
      namaMk: _namaCtrl.text.trim(),
      sks: int.parse(_sksCtrl.text.trim()),
      semester: int.parse(_semesterCtrl.text.trim()),
      dosenPengampu: _dosenCtrl.text.trim(),
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_kodeCtrl, 'Kode Mata Kuliah'),
              _field(_namaCtrl, 'Nama Mata Kuliah'),
              _field(
                _sksCtrl,
                'Jumlah SKS',
                angka: true,
                validator: (value) {
                  final angka = int.tryParse(value ?? '');
                  if (angka == null || angka < 1 || angka > 6) {
                    return 'SKS harus berupa angka 1-6';
                  }
                  return null;
                },
              ),
              _field(
                _semesterCtrl,
                'Semester',
                angka: true,
                validator: (value) {
                  final angka = int.tryParse(value ?? '');
                  if (angka == null || angka < 1 || angka > 14) {
                    return 'Semester harus berupa angka 1-14';
                  }
                  return null;
                },
              ),
              _field(_dosenCtrl, 'Dosen Pengampu'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _simpan,
                  icon: const Icon(Icons.save),
                  label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool angka = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: angka ? TextInputType.number : TextInputType.text,
        inputFormatters: angka
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label wajib diisi';
              }
              return null;
            },
      ),
    );
  }
}