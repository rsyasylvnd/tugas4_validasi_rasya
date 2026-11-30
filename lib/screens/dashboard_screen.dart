import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../services/akademik_service.dart';
import '../widgets/kartu_mahasiswa.dart';
import 'form_mahasiswa.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late List<Mahasiswa> _daftarMahasiswa;
  late List<MataKuliah> _daftarMataKuliah;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _daftarMahasiswa = AkademikService.ambilDataAwalMahasiswa();
    _daftarMataKuliah = AkademikService.ambilDataAwalMataKuliah();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // CREATE dan UPDATE Mahasiswa
  Future<void> _bukaFormMahasiswa({Mahasiswa? mhsEdit}) async {
    final hasil = await Navigator.push<Mahasiswa>(
      context,
      MaterialPageRoute(
        builder: (context) => FormMahasiswaScreen(mahasiswaEdit: mhsEdit),
      ),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        if (mhsEdit == null) {
          _daftarMahasiswa.add(hasil);
        } else {
          final idx = _daftarMahasiswa.indexWhere((m) => m.id == hasil.id);
          if (idx != -1) _daftarMahasiswa[idx] = hasil;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mhsEdit == null
                ? '${hasil.nama} berhasil ditambahkan.'
                : '${hasil.nama} berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  // DELETE Mahasiswa
  Future<void> _konfirmasiHapusMahasiswa(Mahasiswa mhs) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mahasiswa?'),
        content: Text(
          'Yakin ingin menghapus "${mhs.nama}" (NIM: ${mhs.nim})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (yakin == true) {
      setState(() {
        _daftarMahasiswa.removeWhere((item) => item.id == mhs.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${mhs.nama} berhasil dihapus.')),
      );
    }
  }

  // Detail Mahasiswa
  void _lihatDetailMahasiswa(Mahasiswa mhs) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailMahasiswaScreen(mahasiswa: mhs),
      ),
    );
  }

  // Form Mata Kuliah (CREATE dan UPDATE)
  Future<void> _bukaFormMataKuliah({MataKuliah? mkEdit}) async {
    final hasil = await showDialog<MataKuliah>(
      context: context,
      builder: (ctx) => FormMataKuliahDialog(mkEdit: mkEdit),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        if (mkEdit == null) {
          _daftarMataKuliah.add(hasil);
        } else {
          final idx = _daftarMataKuliah.indexWhere((m) => m.id == hasil.id);
          if (idx != -1) _daftarMataKuliah[idx] = hasil;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mkEdit == null
                ? '${hasil.namaMk} berhasil ditambahkan.'
                : '${hasil.namaMk} berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  // DELETE Mata Kuliah
  Future<void> _konfirmasiHapusMataKuliah(MataKuliah mk) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text('Yakin ingin menghapus "${mk.namaMk}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (yakin == true) {
      setState(() {
        _daftarMataKuliah.removeWhere((item) => item.id == mk.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${mk.namaMk} berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Akademik'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Mahasiswa'),
            Tab(icon: Icon(Icons.book), text: 'Mata Kuliah'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab Mahasiswa
          _daftarMahasiswa.isEmpty
              ? const Center(child: Text('Belum ada data mahasiswa'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _daftarMahasiswa.length,
                  itemBuilder: (context, index) {
                    final mhs = _daftarMahasiswa[index];
                    return KartuMahasiswa(
                      mahasiswa: mhs,
                      onTap: () => _lihatDetailMahasiswa(mhs),
                      onEdit: () => _bukaFormMahasiswa(mhsEdit: mhs),
                      onDelete: () => _konfirmasiHapusMahasiswa(mhs),
                    );
                  },
                ),

          // Tab Mata Kuliah
          _daftarMataKuliah.isEmpty
              ? const Center(child: Text('Belum ada data mata kuliah'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _daftarMataKuliah.length,
                  itemBuilder: (context, index) {
                    final mk = _daftarMataKuliah[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(mk.sks.toString()),
                        ),
                        title: Text(mk.namaMk),
                        subtitle: Text(
                          '${mk.kode} • ${mk.sks} SKS • Semester ${mk.semester}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.teal,
                              ),
                              onPressed: () => _bukaFormMataKuliah(mkEdit: mk),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _konfirmasiHapusMataKuliah(mk),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _bukaFormMahasiswa();
          } else {
            _bukaFormMataKuliah();
          }
        },
        icon: const Icon(Icons.add),
        label: Text(
          _tabController.index == 0 ? 'Tambah Mahasiswa' : 'Tambah MK',
        ),
      ),
    );
  }
}

// Dialog Form Mata Kuliah
class FormMataKuliahDialog extends StatefulWidget {
  final MataKuliah? mkEdit;

  const FormMataKuliahDialog({super.key, this.mkEdit});

  @override
  State<FormMataKuliahDialog> createState() => _FormMataKuliahDialogState();
}

class _FormMataKuliahDialogState extends State<FormMataKuliahDialog> {
  late TextEditingController kodeCtrl;
  late TextEditingController namaCtrl;
  late TextEditingController sksCtrl;
  late TextEditingController semCtrl;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    kodeCtrl = TextEditingController(text: widget.mkEdit?.kode ?? '');
    namaCtrl = TextEditingController(text: widget.mkEdit?.namaMk ?? '');
    sksCtrl = TextEditingController(text: widget.mkEdit?.sks.toString() ?? '');
    semCtrl = TextEditingController(
      text: widget.mkEdit?.semester.toString() ?? '',
    );
  }

  @override
  void dispose() {
    kodeCtrl.dispose();
    namaCtrl.dispose();
    sksCtrl.dispose();
    semCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.mkEdit == null ? 'Tambah Mata Kuliah' : 'Edit Mata Kuliah',
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: kodeCtrl,
                decoration: const InputDecoration(labelText: 'Kode MK'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Kode wajib diisi' : null,
              ),
              TextFormField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama MK'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: sksCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'SKS'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1 || n > 6) {
                    return 'SKS harus 1 sampai 6';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: semCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Semester'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1 || n > 14) {
                    return 'Semester harus 1 sampai 14';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              final mk = MataKuliah(
                id: widget.mkEdit?.id ??
                    'MK${DateTime.now().millisecondsSinceEpoch}',
                kode: kodeCtrl.text.trim(),
                namaMk: namaCtrl.text.trim(),
                sks: int.parse(sksCtrl.text.trim()),
                semester: int.parse(semCtrl.text.trim()),
              );
              Navigator.pop(context, mk);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// Halaman Detail Mahasiswa
class DetailMahasiswaScreen extends StatelessWidget {
  final Mahasiswa mahasiswa;

  const DetailMahasiswaScreen({super.key, required this.mahasiswa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Mahasiswa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mahasiswa.nama,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _info('NIM', mahasiswa.nim),
            _info('Program Studi', mahasiswa.prodi),
            _info('Semester', mahasiswa.semester.toString()),
            _info('Email', mahasiswa.email),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }
}