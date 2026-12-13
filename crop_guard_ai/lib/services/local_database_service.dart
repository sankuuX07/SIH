import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crop_guard_ai/models/crop_report.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'crop_reports.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            farmerName TEXT,
            cropName TEXT,
            cropStage TEXT,
            detectionType TEXT,
            detectionName TEXT,
            confidence INTEGER,
            riskLevel TEXT,
            riskScore TEXT,
            weatherSummary TEXT,
            recommendationSummary TEXT,
            monitoringAdvice TEXT,
            imagePath TEXT,
            createdAt TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertReport(CropReport report) async {
    final db = await database;
    return await db.insert(
      'reports',
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CropReport>> getAllReports() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'reports',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => CropReport.fromMap(maps[i]));
  }

  Future<int> deleteReport(int id) async {
    final db = await database;
    return await db.delete(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
