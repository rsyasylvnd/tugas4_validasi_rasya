import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('akademik.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mahasiswa (
        id TEXT PRIMARY KEY,
        nim TEXT NOT NULL,
        nama TEXT NOT NULL,
        prodi TEXT NOT NULL,
        semester INTEGER NOT NULL,
        email TEXT NOT NULL,
        ipk REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mata_kuliah (
        id TEXT PRIMARY KEY,
        kode TEXT NOT NULL,
        namaMk TEXT NOT NULL,
        sks INTEGER NOT NULL,
        semester INTEGER NOT NULL,
        dosenPengampu TEXT NOT NULL
      )
    ''');
  }

  // ===== CRUD MAHASISWA =====
  Future<int> insertMahasiswa(Mahasiswa mhs) async {
    final db = await instance.database;
    return await db.insert(
      'mahasiswa',
      mhs.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Mahasiswa>> getAllMahasiswa() async {
    final db = await instance.database;
    final result = await db.query('mahasiswa', orderBy: 'nama ASC');
    return result.map((map) => Mahasiswa.fromMap(map)).toList();
  }

  Future<int> updateMahasiswa(Mahasiswa mhs) async {
    final db = await instance.database;
    return await db.update(
      'mahasiswa',
      mhs.toMap(),
      where: 'id = ?',
      whereArgs: [mhs.id],
    );
  }

  Future<int> deleteMahasiswa(String id) async {
    final db = await instance.database;
    return await db.delete(
      'mahasiswa',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===== CRUD MATA KULIAH =====
  Future<int> insertMataKuliah(MataKuliah mk) async {
    final db = await instance.database;
    return await db.insert(
      'mata_kuliah',
      mk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await instance.database;
    final result = await db.query('mata_kuliah', orderBy: 'semester ASC');
    return result.map((map) => MataKuliah.fromMap(map)).toList();
  }

  Future<int> updateMataKuliah(MataKuliah mk) async {
    final db = await instance.database;
    return await db.update(
      'mata_kuliah',
      mk.toMap(),
      where: 'id = ?',
      whereArgs: [mk.id],
    );
  }

  Future<int> deleteMataKuliah(String id) async {
    final db = await instance.database;
    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}