import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(AppConstants.dbName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE ${AppConstants.tableUserProfile} (
          userId TEXT PRIMARY KEY,
          username TEXT,
          imagePath TEXT
        )
      ''');
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const boolType = 'INTEGER NOT NULL';

    // Wallet Table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableWallet} (
        id $idType,
        name $textType,
        balance $realType,
        type $textType
      )
    ''');

    // Category Table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableCategory} (
        id $idType,
        name $textType,
        icon $textType,
        color $textType,
        type $textType,
        isActive $boolType
      )
    ''');

    // Transaction Table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableTransaction} (
        id $idType,
        amount $realType,
        type $textType,
        categoryId $integerType,
        walletId $integerType,
        date $textType,
        note $textType,
        isRecurring $boolType,
        createdAt $textType,
        FOREIGN KEY (categoryId) REFERENCES ${AppConstants.tableCategory} (id) ON DELETE CASCADE,
        FOREIGN KEY (walletId) REFERENCES ${AppConstants.tableWallet} (id) ON DELETE CASCADE
      )
    ''');

    // Budget Table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableBudget} (
        id $idType,
        categoryId $integerType,
        limitAmount $realType,
        month $integerType,
        year $integerType,
        FOREIGN KEY (categoryId) REFERENCES ${AppConstants.tableCategory} (id) ON DELETE CASCADE
      )
    ''');

    // User Profile Table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableUserProfile} (
        userId $textType PRIMARY KEY,
        username $textType,
        imagePath TEXT
      )
    ''');

    // Insert Default Categories
    await _insertDefaultCategories(db);
    // Insert Default Wallet (Cash)
    await _insertDefaultWallet(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = [
      {
        'name': 'Food',
        'icon': 'fastfood',
        'color': '0xFFFF5722',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Transport',
        'icon': 'commute',
        'color': '0xFF2196F3',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Rent',
        'icon': 'home',
        'color': '0xFF9C27B0',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Utilities',
        'icon': 'lightbulb',
        'color': '0xFFFFC107',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Shopping',
        'icon': 'shopping_bag',
        'color': '0xFFE91E63',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Entertainment',
        'icon': 'movie',
        'color': '0xFF673AB7',
        'type': 'Expense',
        'isActive': 1,
      },
      {
        'name': 'Salary',
        'icon': 'attach_money',
        'color': '0xFF4CAF50',
        'type': 'Income',
        'isActive': 1,
      },
      {
        'name': 'Freelance',
        'icon': 'computer',
        'color': '0xFF00BCD4',
        'type': 'Income',
        'isActive': 1,
      },
    ];

    for (var cat in categories) {
      await db.insert(AppConstants.tableCategory, cat);
    }
  }

  Future<void> _insertDefaultWallet(Database db) async {
    await db.insert(AppConstants.tableWallet, {
      'name': 'Cash',
      'balance': 0.0,
      'type': 'Cash',
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
