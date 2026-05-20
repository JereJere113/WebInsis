import 'package:flutter/foundation.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/user_model.dart';
import '../models/beasiswa_model.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Store untuk users dan beasiswa
  final _userStore = intMapStoreFactory.store('users');
  final _beasiswaStore = intMapStoreFactory.store('beasiswa');

  // Getter database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // =====================
  // INISIALISASI DATABASE
  // =====================
  Future<Database> _initDatabase() async {
    Database db;

    if (kIsWeb) {
      // Untuk web, pakai sembast_web
      final factory = databaseFactoryWeb;
      db = await factory.openDatabase('beasiswa_app.db');
    } else {
      // Untuk mobile/desktop, pakai sembast_io
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, 'beasiswa_app.db');
      db = await databaseFactoryIo.openDatabase(dbPath);
    }

    // Insert data awal jika kosong
    await _seedInitialData(db);

    return db;
  }

  // Insert data awal jika database masih kosong
  Future<void> _seedInitialData(Database db) async {
    // Cek apakah users kosong
    final userCount = await _userStore.count(db);
    if (userCount == 0) {
      // Insert akun admin default
      await _userStore.add(db, {
        'nama': 'Administrator',
        'email': 'admin@gmail.com',
        'password': 'admin123',
        'role': 'admin',
      });
    }

    // Cek apakah beasiswa kosong
    final beasiswaCount = await _beasiswaStore.count(db);
    if (beasiswaCount == 0) {
      // Insert beasiswa contoh
      await _beasiswaStore.add(db, {
        'nama_beasiswa': 'Beasiswa KIP-K',
        'deskripsi':
            'Beasiswa Kartu Indonesia Pintar Kuliah (KIP-K) merupakan bantuan biaya pendidikan dari pemerintah untuk mahasiswa yang memiliki keterbatasan ekonomi namun berprestasi.',
        'persyaratan':
            '1. Mahasiswa aktif semester 1-8\n2. IPK minimal 3.00\n3. Surat keterangan tidak mampu dari kelurahan\n4. Fotocopy KTP dan KK\n5. Slip gaji/penghasilan orang tua',
        'tanggal_buka': '2026-05-01',
        'tanggal_tutup': '2026-05-31',
        'pengajuan_ke': 'Bagian Kemahasiswaan Gedung Rektorat Lt. 2',
        'format_surat':
            'SURAT PERMOHONAN BEASISWA KIP-K\n\nYang bertanda tangan di bawah ini:\nNama            : ...................\nNIM             : ...................\nProgram Studi   : ...................\nSemester        : ...................\n\nDengan ini mengajukan permohonan beasiswa KIP-K untuk periode 2026.\n\nDemikian surat ini dibuat dengan sebenarnya.\n\n................, .......... 2026\nPemohon,\n\n\n(.....................)\nNIM: ...................',
        'created_at': DateTime.now().toIso8601String(),
      });

      // Tambah satu lagi sebagai contoh
      await _beasiswaStore.add(db, {
        'nama_beasiswa': 'Beasiswa Unggulan',
        'deskripsi':
            'Beasiswa Unggulan diberikan kepada mahasiswa berprestasi akademik dengan IPK tinggi dan aktif dalam kegiatan kemahasiswaan.',
        'persyaratan':
            '1. IPK minimal 3.50\n2. Aktif dalam organisasi kemahasiswaan\n3. Sertifikat prestasi (akademik/non-akademik)\n4. Surat rekomendasi dosen wali\n5. Essay motivasi (min. 500 kata)',
        'tanggal_buka': '2026-04-01',
        'tanggal_tutup': '2026-04-30',
        'pengajuan_ke': 'Bagian Akademik Fakultas',
        'format_surat':
            'SURAT PERMOHONAN BEASISWA UNGGULAN\n\nKepada Yth.\nDekan Fakultas\ndi Tempat\n\nYang bertanda tangan di bawah ini:\nNama            : ...................\nNIM             : ...................\nIPK             : ...................\nProgram Studi   : ...................\n\nMengajukan permohonan untuk mendapatkan Beasiswa Unggulan tahun 2026.\n\nHormat saya,\n\n\n(.....................)',
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  // =====================
  // OPERASI USER
  // =====================

  // Register user baru
  Future<int> registerUser(User user) async {
    final db = await database;

    // Cek apakah email sudah terdaftar
    final finder = Finder(filter: Filter.equals('email', user.email));
    final existing = await _userStore.findFirst(db, finder: finder);
    if (existing != null) return -1;

    // Insert user baru
    final id = await _userStore.add(db, user.toMap());
    return id;
  }

  // Login — cek email dan password
  Future<User?> loginUser(String email, String password) async {
    final db = await database;
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('email', email),
        Filter.equals('password', password),
      ]),
    );

    final record = await _userStore.findFirst(db, finder: finder);
    if (record != null) {
      final data = Map<String, dynamic>.from(record.value);
      data['id'] = record.key;
      return User.fromMap(data);
    }
    return null;
  }

  // Ambil user berdasarkan ID
  Future<User?> getUserById(int id) async {
    final db = await database;
    final record = await _userStore.record(id).get(db);
    if (record != null) {
      final data = Map<String, dynamic>.from(record);
      data['id'] = id;
      return User.fromMap(data);
    }
    return null;
  }

  // =====================
  // OPERASI BEASISWA
  // =====================

  // Ambil semua beasiswa
  Future<List<Beasiswa>> getAllBeasiswa() async {
    final db = await database;
    final finder = Finder(
      sortOrders: [SortOrder('created_at', false)], // descending (terbaru di atas)
    );
    final records = await _beasiswaStore.find(db, finder: finder);

    return records.map((record) {
      final data = Map<String, dynamic>.from(record.value);
      data['id'] = record.key;
      return Beasiswa.fromMap(data);
    }).toList();
  }

  // Ambil beasiswa berdasarkan ID
  Future<Beasiswa?> getBeasiswaById(int id) async {
    final db = await database;
    final record = await _beasiswaStore.record(id).get(db);
    if (record != null) {
      final data = Map<String, dynamic>.from(record);
      data['id'] = id;
      return Beasiswa.fromMap(data);
    }
    return null;
  }

  // Tambah beasiswa baru
  Future<int> insertBeasiswa(Beasiswa beasiswa) async {
    final db = await database;
    final id = await _beasiswaStore.add(db, beasiswa.toMap());
    return id;
  }

  // Hapus beasiswa berdasarkan ID
  Future<int> deleteBeasiswa(int id) async {
    final db = await database;
    await _beasiswaStore.record(id).delete(db);
    return 1;
  }

  // Cari beasiswa berdasarkan keyword
  Future<List<Beasiswa>> searchBeasiswa(String keyword) async {
    final db = await database;
    final finder = Finder(
      filter: Filter.matches('nama_beasiswa', keyword),
      sortOrders: [SortOrder('created_at', false)],
    );
    final records = await _beasiswaStore.find(db, finder: finder);

    return records.map((record) {
      final data = Map<String, dynamic>.from(record.value);
      data['id'] = record.key;
      return Beasiswa.fromMap(data);
    }).toList();
  }

  // Tutup database
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
