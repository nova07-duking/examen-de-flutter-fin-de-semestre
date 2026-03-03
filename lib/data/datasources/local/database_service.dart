import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finances.db');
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

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';
    const doubleType = 'REAL NOT NULL';

    // Table Utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        email TEXT NOT NULL UNIQUE,
        password $textType,
        currency TEXT NOT NULL DEFAULT 'FCFA'
      )
    ''');

    // Table Catégories
    await db.execute('''
      CREATE TABLE categories (
        id $idType,
        name $textType,
        icon $textType,
        color $textType,
        is_default $boolType
      )
    ''');

    // Table Transactions
    await db.execute('''
      CREATE TABLE transactions (
        id $idType,
        amount $doubleType,
        date $textType,
        note TEXT,
        type $textType,
        category_id $textType,
        user_id $textType,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Table Budgets
    await db.execute('''
      CREATE TABLE budgets (
        id $idType,
        category_id $textType,
        limit_amount $doubleType,
        month $textType,
        user_id $textType,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // Utilitaire pour réinitialiser la DB (debug)
  Future<void> deleteDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'finances.db');
    await deleteDatabase(path);
    _database = null;
  }
}