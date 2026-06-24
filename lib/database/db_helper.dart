import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {
  static Database? _db;
  static const String DB_NAME = 'spk_tanaman_topsis.db';
  static const String tableKriteria = 'kriteria';
  static const String tableAlternatif = 'alternatif';

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    var dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, DB_NAME);
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  void _onCreate(Database db, int version) async {
    // 1. Buat Tabel Kriteria
    await db.execute('''
      CREATE TABLE $tableKriteria(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT,
        bobot REAL,
        jenis TEXT
      )
    ''');

    // 2. Buat Tabel Alternatif (Awalnya hanya ID dan Nama)
    await db.execute('''
      CREATE TABLE $tableAlternatif(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT
      )
    ''');

    // 3. Seed Kriteria Awal & Tambah Kolom ke Tabel Alternatif
    List<Map<String, dynamic>> kriteriaAwal = [
      {'nama': 'n', 'bobot': 0.30, 'jenis': 'Cost'},
      {'nama': 'p', 'bobot': 0.25, 'jenis': 'Cost'},
      {'nama': 'k', 'bobot': 0.25, 'jenis': 'Cost'},
      {'nama': 'temperature', 'bobot': 0.35, 'jenis': 'Cost'},
      {'nama': 'humidity', 'bobot': 0.25, 'jenis': 'Cost'},
      {'nama': 'ph', 'bobot': 0.25, 'jenis': 'Cost'},
      {'nama': 'rainfall', 'bobot': 0.35, 'jenis': 'Benefit'},
    ];

    for (var k in kriteriaAwal) {
      await db.insert(tableKriteria, k);
      await db.execute("ALTER TABLE $tableAlternatif ADD COLUMN ${k['nama']} REAL DEFAULT 0.0");
    }

    // 4. Seed Data Alternatif (50 Data Tanaman)
    List<Map<String, dynamic>> datasetExcel = [
      // 22 Data Original
      {'nama': 'apple', 'n': 20.8, 'p': 134.22, 'k': 199.89, 'temperature': 22.63, 'humidity': 92.33, 'ph': 5.93, 'rainfall': 112.65},
      {'nama': 'banana', 'n': 100.23, 'p': 82.01, 'k': 50.05, 'temperature': 27.38, 'humidity': 80.36, 'ph': 5.98, 'rainfall': 104.63},
      {'nama': 'blackgram', 'n': 40.02, 'p': 67.47, 'k': 19.24, 'temperature': 29.97, 'humidity': 65.12, 'ph': 7.13, 'rainfall': 67.88},
      {'nama': 'chickpea', 'n': 40.09, 'p': 67.79, 'k': 79.92, 'temperature': 18.87, 'humidity': 16.86, 'ph': 7.34, 'rainfall': 80.06},
      {'nama': 'coconut', 'n': 21.98, 'p': 16.93, 'k': 30.59, 'temperature': 27.41, 'humidity': 94.84, 'ph': 5.98, 'rainfall': 175.69},
      {'nama': 'coffee', 'n': 101.2, 'p': 28.74, 'k': 29.94, 'temperature': 25.54, 'humidity': 58.87, 'ph': 6.79, 'rainfall': 158.07},
      {'nama': 'cotton', 'n': 117.77, 'p': 46.24, 'k': 19.56, 'temperature': 23.99, 'humidity': 79.84, 'ph': 6.91, 'rainfall': 80.4},
      {'nama': 'grapes', 'n': 23.18, 'p': 132.53, 'k': 200.11, 'temperature': 23.85, 'humidity': 81.88, 'ph': 6.03, 'rainfall': 69.61},
      {'nama': 'jute', 'n': 78.4, 'p': 46.86, 'k': 39.99, 'temperature': 24.96, 'humidity': 79.64, 'ph': 6.73, 'rainfall': 174.79},
      {'nama': 'kidneybeans', 'n': 20.75, 'p': 67.54, 'k': 20.05, 'temperature': 20.12, 'humidity': 21.61, 'ph': 5.75, 'rainfall': 105.92},
      {'nama': 'lentil', 'n': 18.77, 'p': 68.36, 'k': 19.41, 'temperature': 24.51, 'humidity': 64.8, 'ph': 6.93, 'rainfall': 45.68},
      {'nama': 'maize', 'n': 77.76, 'p': 48.44, 'k': 19.79, 'temperature': 22.39, 'humidity': 65.09, 'ph': 6.25, 'rainfall': 84.77},
      {'nama': 'mango', 'n': 20.07, 'p': 27.18, 'k': 29.92, 'temperature': 31.21, 'humidity': 50.16, 'ph': 5.77, 'rainfall': 94.7},
      {'nama': 'mothbeans', 'n': 21.44, 'p': 48.01, 'k': 20.23, 'temperature': 28.19, 'humidity': 53.16, 'ph': 6.83, 'rainfall': 51.2},
      {'nama': 'mungbean', 'n': 20.99, 'p': 47.28, 'k': 19.87, 'temperature': 28.53, 'humidity': 85.5, 'ph': 6.72, 'rainfall': 48.44},
      {'nama': 'muskmelon', 'n': 100.32, 'p': 17.72, 'k': 50.08, 'temperature': 28.66, 'humidity': 92.34, 'ph': 6.36, 'rainfall': 24.69},
      {'nama': 'orange', 'n': 19.58, 'p': 16.55, 'k': 10.01, 'temperature': 22.77, 'humidity': 92.17, 'ph': 7.02, 'rainfall': 110.47},
      {'nama': 'papaya', 'n': 49.88, 'p': 59.05, 'k': 50.04, 'temperature': 33.72, 'humidity': 92.4, 'ph': 6.74, 'rainfall': 142.63},
      {'nama': 'pigeonpeas', 'n': 20.73, 'p': 67.73, 'k': 20.29, 'temperature': 27.74, 'humidity': 48.06, 'ph': 5.79, 'rainfall': 149.46},
      {'nama': 'pomegranate', 'n': 18.87, 'p': 18.75, 'k': 40.21, 'temperature': 21.84, 'humidity': 90.13, 'ph': 6.43, 'rainfall': 107.53},
      {'nama': 'rice', 'n': 79.89, 'p': 47.58, 'k': 39.87, 'temperature': 23.69, 'humidity': 82.27, 'ph': 6.43, 'rainfall': 236.18},
      {'nama': 'watermelon', 'n': 99.42, 'p': 17.0, 'k': 50.22, 'temperature': 25.59, 'humidity': 85.16, 'ph': 6.5, 'rainfall': 50.79},

      // 28 Data Tambahan Baru
      {'nama': 'tomato', 'n': 41.2, 'p': 55.4, 'k': 45.1, 'temperature': 24.5, 'humidity': 72.1, 'ph': 6.1, 'rainfall': 85.4},
      {'nama': 'potato', 'n': 32.5, 'p': 62.3, 'k': 54.2, 'temperature': 18.2, 'humidity': 65.5, 'ph': 5.6, 'rainfall': 72.3},
      {'nama': 'soybean', 'n': 22.1, 'p': 58.7, 'k': 33.4, 'temperature': 26.1, 'humidity': 61.2, 'ph': 6.5, 'rainfall': 105.2},
      {'nama': 'wheat', 'n': 85.4, 'p': 42.1, 'k': 41.5, 'temperature': 20.5, 'humidity': 52.3, 'ph': 6.4, 'rainfall': 65.1},
      {'nama': 'barley', 'n': 52.3, 'p': 31.4, 'k': 32.1, 'temperature': 16.4, 'humidity': 56.7, 'ph': 6.1, 'rainfall': 52.4},
      {'nama': 'oat', 'n': 61.2, 'p': 41.5, 'k': 42.6, 'temperature': 18.9, 'humidity': 61.4, 'ph': 6.0, 'rainfall': 68.5},
      {'nama': 'cabbage', 'n': 105.6, 'p': 52.4, 'k': 53.1, 'temperature': 17.5, 'humidity': 82.3, 'ph': 6.6, 'rainfall': 95.2},
      {'nama': 'carrot', 'n': 31.4, 'p': 42.6, 'k': 62.1, 'temperature': 16.8, 'humidity': 66.4, 'ph': 6.1, 'rainfall': 54.6},
      {'nama': 'onion', 'n': 52.1, 'p': 41.3, 'k': 63.5, 'temperature': 21.2, 'humidity': 67.8, 'ph': 6.2, 'rainfall': 42.5},
      {'nama': 'garlic', 'n': 42.5, 'p': 41.8, 'k': 51.4, 'temperature': 18.5, 'humidity': 62.1, 'ph': 6.4, 'rainfall': 52.8},
      {'nama': 'spinach', 'n': 82.4, 'p': 42.1, 'k': 41.6, 'temperature': 21.5, 'humidity': 76.2, 'ph': 6.6, 'rainfall': 82.4},
      {'nama': 'lettuce', 'n': 62.3, 'p': 32.4, 'k': 42.1, 'temperature': 17.4, 'humidity': 71.5, 'ph': 6.3, 'rainfall': 62.5},
      {'nama': 'pepper', 'n': 42.1, 'p': 52.3, 'k': 41.8, 'temperature': 26.4, 'humidity': 66.8, 'ph': 6.1, 'rainfall': 72.6},
      {'nama': 'cucumber', 'n': 31.8, 'p': 42.5, 'k': 52.4, 'temperature': 24.8, 'humidity': 76.4, 'ph': 6.1, 'rainfall': 82.1},
      {'nama': 'pumpkin', 'n': 41.5, 'p': 51.4, 'k': 52.1, 'temperature': 23.2, 'humidity': 71.2, 'ph': 6.1, 'rainfall': 62.8},
      {'nama': 'sunflower', 'n': 51.4, 'p': 42.1, 'k': 41.5, 'temperature': 26.5, 'humidity': 56.4, 'ph': 6.4, 'rainfall': 52.4},
      {'nama': 'peanut', 'n': 22.4, 'p': 52.1, 'k': 31.8, 'temperature': 27.1, 'humidity': 51.4, 'ph': 6.1, 'rainfall': 62.1},
      {'nama': 'sugarcane', 'n': 122.4, 'p': 62.5, 'k': 81.4, 'temperature': 31.2, 'humidity': 81.5, 'ph': 6.6, 'rainfall': 155.4},
      {'nama': 'tea', 'n': 102.5, 'p': 32.1, 'k': 42.4, 'temperature': 21.5, 'humidity': 86.4, 'ph': 5.4, 'rainfall': 205.6},
      {'nama': 'cocoa', 'n': 82.1, 'p': 41.5, 'k': 52.4, 'temperature': 28.5, 'humidity': 81.2, 'ph': 6.1, 'rainfall': 185.4},
      {'nama': 'rubber', 'n': 61.4, 'p': 31.8, 'k': 42.5, 'temperature': 28.8, 'humidity': 82.1, 'ph': 5.6, 'rainfall': 205.1},
      {'nama': 'cassava', 'n': 32.1, 'p': 21.5, 'k': 42.1, 'temperature': 28.4, 'humidity': 66.4, 'ph': 5.6, 'rainfall': 122.5},
      {'nama': 'sweet potato', 'n': 41.8, 'p': 51.4, 'k': 61.2, 'temperature': 25.1, 'humidity': 71.5, 'ph': 6.1, 'rainfall': 92.4},
      {'nama': 'yam', 'n': 31.5, 'p': 41.2, 'k': 51.8, 'temperature': 27.2, 'humidity': 76.1, 'ph': 6.1, 'rainfall': 112.5},
      {'nama': 'sorghum', 'n': 61.2, 'p': 41.5, 'k': 41.8, 'temperature': 29.1, 'humidity': 51.2, 'ph': 6.4, 'rainfall': 62.4},
      {'nama': 'millet', 'n': 41.5, 'p': 31.2, 'k': 32.1, 'temperature': 31.5, 'humidity': 41.5, 'ph': 6.6, 'rainfall': 42.1},
      {'nama': 'rye', 'n': 51.2, 'p': 32.4, 'k': 31.5, 'temperature': 15.2, 'humidity': 56.4, 'ph': 6.1, 'rainfall': 52.1},
      {'nama': 'alfalfa', 'n': 21.5, 'p': 41.8, 'k': 51.4, 'temperature': 21.4, 'humidity': 56.8, 'ph': 6.7, 'rainfall': 62.5},
    ];
    for (var t in datasetExcel) {
      await db.insert(tableAlternatif, t);
    }
  }

  Future<void> addNewKriteriaColumn(String namaKriteria) async {
    final dbClient = await db;
    var result = await dbClient.rawQuery("PRAGMA table_info($tableAlternatif)");
    bool exists = result.any((col) => col['name'] == namaKriteria.toLowerCase());

    if (!exists) {
      await dbClient.execute("ALTER TABLE $tableAlternatif ADD COLUMN $namaKriteria REAL DEFAULT 0.0");
    }
  }

  Future<List<Map<String, dynamic>>> getKriteria() async => (await db).query(tableKriteria);
  Future<List<Map<String, dynamic>>> getAlternatif() async => (await db).query(tableAlternatif);
}