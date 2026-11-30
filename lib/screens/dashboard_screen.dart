import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../services/akademik_service.dart';
import '../services/database_helper.dart';
import '../widgets/kartu_mahasiswa.dart';
import 'detail_mahasiswa_screen.dart';
import 'form_mahasiswa_screen.dart';
import 'form_mata_kuliah_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabAktif = 0;
  bool _isLoading = true;
  String _kataKunci = '';

  List<Mahasiswa> _daftarMahasiswa = [];
  List<MataKuliah> _daftarMataKuliah = [];

  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _muatSemuaData();
  }

  Future<void> _muatSemuaData() async {
    setState(() => _isLoading = true);

    try {
      var mhsList = await _db.getAllMahasiswa();
      var mkList = await _db.getAllMataKuliah();

      if (mhsList.isEmpty && mkList.isEmpty) {
        for (final m in AkademikService.ambilDataAwalMahasiswa()) {
          await _db.insertMahasiswa(m);
        }

        for (final mk in AkademikService.ambilDataAwalMataKuliah()) {
          await _db.insertMataKuliah(mk);
        }

        mhsList = await _db.getAllMahasiswa();
        mkList = await _db.getAllMataKuliah();
      }

      if (!mounted) return;

      setState(() {
        _daftarMahasiswa = mhsList;
        _daftarMataKuliah = mkList;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _tampilkanPesan('Gagal memuat database: $e', isError: true);
    }
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  Future<void> _bukaFormMahasiswa({Mahasiswa? mhsEdit}) async {
    final hasil = await Navigator.push<Mahasiswa>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMahasiswaScreen(mahasiswaEdit: mhsEdit),
      ),
    );

    if (hasil == null) return;

    try {
      if (mhsEdit == null) {
        await _db.insertMahasiswa(hasil);
        _tampilkanPesan('Mahasiswa ${hasil.nama} tersimpan ke SQLite');
      } else {
        await _db.updateMahasiswa(hasil);
        _tampilkanPesan('Data ${hasil.nama} berhasil diperbarui');
      }

      await _muatSemuaData();
    } catch (e) {
      _tampilkanPesan('Operasi gagal: $e', isError: true);
    }
  }

  Future<void> _hapusMahasiswa(Mahasiswa mhs) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Permanen'),
        content: Text(
          'Yakin ingin menghapus ${mhs.nama} dari database lokal?',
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

    if (konfirmasi == true) {
      try {
        await _db.deleteMahasiswa(mhs.id);
        await _muatSemuaData();
        _tampilkanPesan('${mhs.nama} dihapus dari database');
      } catch (e) {
        _tampilkanPesan('Gagal menghapus: $e', isError: true);
      }
    }
  }

  Future<void> _bukaFormMataKuliah({MataKuliah? mkEdit}) async {
    final hasil = await Navigator.push<MataKuliah>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMataKuliahScreen(mataKuliahEdit: mkEdit),
      ),
    );

    if (hasil == null) return;

    try {
      if (mkEdit == null) {
        await _db.insertMataKuliah(hasil);
        _tampilkanPesan(
          'Mata kuliah ${hasil.namaMk} tersimpan ke SQLite',
        );
      } else {
        await _db.updateMataKuliah(hasil);
        _tampilkanPesan('Mata kuliah ${hasil.namaMk} diperbarui');
      }

      await _muatSemuaData();
    } catch (e) {
      _tampilkanPesan('Operasi gagal: $e', isError: true);
    }
  }

  Future<void> _hapusMataKuliah(MataKuliah mk) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah'),
        content: Text('Hapus ${mk.namaMk} (${mk.kode}) dari SQLite?'),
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

    if (konfirmasi == true) {
      try {
        await _db.deleteMataKuliah(mk.id);
        await _muatSemuaData();
        _tampilkanPesan('${mk.namaMk} dihapus dari database');
      } catch (e) {
        _tampilkanPesan('Gagal menghapus: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Akademik SQLite'),
        backgroundColor: warna.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Database',
            icon: const Icon(Icons.refresh),
            onPressed: _muatSemuaData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tabAktif == 0
            ? _bukaFormMahasiswa()
            : _bukaFormMataKuliah(),
        icon: const Icon(Icons.add),
        label: Text(_tabAktif == 0 ? 'Mahasiswa' : 'Mata Kuliah'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabAktif,
        onDestinationSelected: (idx) {
          setState(() => _tabAktif = idx);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Mahasiswa',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Mata Kuliah',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tabAktif == 0
              ? _bangunTabMahasiswa()
              : _bangunTabMataKuliah(),
    );
  }

  Widget _bangunTabMahasiswa() {
    final hasilFilter = _daftarMahasiswa.where((m) {
      final q = _kataKunci.toLowerCase();
      return m.nama.toLowerCase().contains(q) || m.nim.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Cari nama atau NIM di SQLite...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (val) => setState(() => _kataKunci = val),
          ),
        ),
        Expanded(
          child: hasilFilter.isEmpty
              ? const Center(
                  child: Text('Belum ada data mahasiswa di database.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: hasilFilter.length,
                  itemBuilder: (context, index) {
                    final mhs = hasilFilter[index];

                    return KartuMahasiswa(
                      mahasiswa: mhs,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailMahasiswaScreen(
                              mahasiswa: mhs,
                              onEdit: () =>
                                  _bukaFormMahasiswa(mhsEdit: mhs),
                              onDelete: () => _hapusMahasiswa(mhs),
                            ),
                          ),
                        );
                      },
                      onEdit: () => _bukaFormMahasiswa(mhsEdit: mhs),
                      onDelete: () => _hapusMahasiswa(mhs),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _bangunTabMataKuliah() {
    final totalSks = _daftarMataKuliah.fold(
      0,
      (sum, mk) => sum + mk.sks,
    );

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Tersimpan: ${_daftarMataKuliah.length} Mata Kuliah • Total $totalSks SKS',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: _daftarMataKuliah.isEmpty
              ? const Center(
                  child: Text('Belum ada data mata kuliah.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: _daftarMataKuliah.length,
                  itemBuilder: (context, index) {
                    final mk = _daftarMataKuliah[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${mk.sks}'),
                        ),
                        title: Text(
                          '${mk.kode} - ${mk.namaMk}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Sem. ${mk.semester} • Dosen: ${mk.dosenPengampu}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.teal,
                              ),
                              onPressed: () =>
                                  _bukaFormMataKuliah(mkEdit: mk),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _hapusMataKuliah(mk),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}