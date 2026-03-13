// File: cfagard_mobile/lib/local_db/database_helper.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _dbName = 'cfagard.db';
  static const _dbVersion = 1;
  static const tableHistorique = 'historique';

  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableHistorique (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            verdict TEXT NOT NULL,
            score_confiance REAL NOT NULL,
            miniature_path TEXT NOT NULL,
            date_sauvegarde TEXT NOT NULL,
            anomalies TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
