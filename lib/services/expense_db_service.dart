import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/expense.dart';

/// Handles all local persistence for expenses using a real SQLite database
/// via sqflite (Step 3: Store expense records locally).
///
/// This is a thin data-access layer: it only knows how to talk to the
/// database. All app-level logic (totals, filtering, budget comparisons)
/// lives in [ExpenseController].
class ExpenseDbService {
  static const String _dbName = 'expense_tracker.db';
  static const String _table = 'expenses';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT
          )
        ''');
      },
    );
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'date DESC');
    return rows.map((row) => Expense.fromMap(row)).toList();
  }

  Future<void> insertExpense(Expense expense) async {
    final db = await database;
    await db.insert(
      _table,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateExpense(Expense expense) async {
    final db = await database;
    await db.update(
      _table,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
