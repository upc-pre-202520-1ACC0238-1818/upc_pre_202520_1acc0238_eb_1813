import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/core/constants/database_constants.dart';

class AppDatabase {
  static final _instance = AppDatabase._();

  AppDatabase._();

  factory AppDatabase() {
    return _instance;
  }

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database as Database;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), DatabaseConstants.databaseName);
    return openDatabase(
      path,
      version: DatabaseConstants.version,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE ${DatabaseConstants.playersTableName} (
          id TEXT PRIMARY KEY,
          nombre TEXT,
          pais TEXT,
          edad INTEGER,
          posicion TEXT,
          peso INTEGER,
          goles_seleccion INTEGER,
          partidos_seleccion INTEGER,
          mundiales_jugados INTEGER,
          numero_camiseta INTEGER
        )
      ''');
      },
    );
  }
}