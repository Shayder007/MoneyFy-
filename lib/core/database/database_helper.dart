import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Único ponto de contato com o SQLite bruto.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'gastos_fixos_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE gastos_fixos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        valor REAL NOT NULL,
        diaVencimento INTEGER NOT NULL,
        categoriaId INTEGER NOT NULL,
        ativo INTEGER NOT NULL DEFAULT 1,
        notificarAtivo INTEGER NOT NULL DEFAULT 1,
        diasAntecedencia INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE gastos_fixos_status (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gastoFixoId INTEGER NOT NULL,
        mesReferencia TEXT NOT NULL,
        pago INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (gastoFixoId) REFERENCES gastos_fixos (id) ON DELETE CASCADE,
        UNIQUE (gastoFixoId, mesReferencia)
      )
    ''');
  }
}
