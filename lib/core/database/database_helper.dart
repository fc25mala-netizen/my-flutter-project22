import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pos_system.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // Create tables as before
    await db.execute('''
      CREATE TABLE Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        full_name TEXT,
        role TEXT DEFAULT 'user',
        branch_id INTEGER,
        can_discount BOOLEAN DEFAULT 0,
        can_see_cost BOOLEAN DEFAULT 0,
        can_delete_invoice BOOLEAN DEFAULT 0,
        can_sell_below_cost BOOLEAN DEFAULT 0,
        is_active BOOLEAN DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE ActivityLogs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        action_type TEXT,
        description TEXT,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(user_id) REFERENCES Users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        primary_barcode TEXT UNIQUE, 
        name_trade TEXT NOT NULL, 
        name_scientific TEXT, 
        category_id INTEGER,
        image_path TEXT,
        pack_size INTEGER DEFAULT 1, 
        min_stock_alert INTEGER DEFAULT 10,
        is_deleted BOOLEAN DEFAULT 0,
        FOREIGN KEY(category_id) REFERENCES Categories(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE MedicineBarcodes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        barcode TEXT UNIQUE NOT NULL,
        FOREIGN KEY(medicine_id) REFERENCES Medicines(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        balance_iqd REAL DEFAULT 0,
        balance_usd REAL DEFAULT 0,
        is_deleted BOOLEAN DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE Customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        total_debt REAL DEFAULT 0,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Stocks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        batch_number TEXT,
        expiry_date TEXT NOT NULL,
        total_quantity_smallest_unit INTEGER DEFAULT 0, 
        cost_price_pack REAL NOT NULL,
        sell_price_pack REAL NOT NULL, 
        sell_price_part REAL,          
        supplier_id INTEGER,
        branch_id INTEGER,
        FOREIGN KEY(medicine_id) REFERENCES Medicines(id),
        FOREIGN KEY(supplier_id) REFERENCES Suppliers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE PurchaseInvoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_ref_number TEXT, 
        supplier_id INTEGER NOT NULL,
        date_time TEXT DEFAULT CURRENT_TIMESTAMP,
        currency TEXT DEFAULT 'IQD',
        exchange_rate REAL DEFAULT 1,
        total_amount REAL,
        discount REAL DEFAULT 0,
        paid_amount REAL,
        remaining_amount REAL,
        is_deleted BOOLEAN DEFAULT 0,
        FOREIGN KEY(supplier_id) REFERENCES Suppliers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE PurchaseItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        medicine_id INTEGER NOT NULL,
        expiry_date TEXT,
        unit_type TEXT NOT NULL,
        quantity_entered INTEGER, 
        calculated_total_smallest_units INTEGER,
        bonus INTEGER DEFAULT 0,
        cost REAL, 
        FOREIGN KEY(invoice_id) REFERENCES PurchaseInvoices(id),
        FOREIGN KEY(medicine_id) REFERENCES Medicines(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE SupplierReturns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER NOT NULL,
        date_time TEXT DEFAULT CURRENT_TIMESTAMP,
        total_value REAL,
        note TEXT,
        FOREIGN KEY(supplier_id) REFERENCES Suppliers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE SupplierReturnItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        return_id INTEGER,
        medicine_id INTEGER,
        stock_id INTEGER, 
        quantity INTEGER, 
        reason TEXT,
        FOREIGN KEY(return_id) REFERENCES SupplierReturns(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE SalesInvoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_uuid TEXT UNIQUE, 
        user_id INTEGER,
        customer_id INTEGER,
        date_time TEXT DEFAULT CURRENT_TIMESTAMP,
        total_amount REAL,
        discount_amount REAL DEFAULT 0,
        final_amount REAL,
        status TEXT DEFAULT 'COMPLETED',
        is_synced BOOLEAN DEFAULT 0,
        FOREIGN KEY(user_id) REFERENCES Users(id),
        FOREIGN KEY(customer_id) REFERENCES Customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE SaleItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        stock_id INTEGER NOT NULL, 
        medicine_id INTEGER,
        unit_type TEXT NOT NULL,
        quantity_entered INTEGER, 
        price_sold REAL, 
        total_row REAL,
        FOREIGN KEY(invoice_id) REFERENCES SalesInvoices(id),
        FOREIGN KEY(stock_id) REFERENCES Stocks(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT,
        amount REAL,
        note TEXT,
        date_time TEXT DEFAULT CURRENT_TIMESTAMP,
        user_id INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE CashBox (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_only TEXT, 
        opening_balance REAL DEFAULT 0, 
        closing_balance REAL DEFAULT 0, 
        actual_cash REAL, 
        difference REAL,
        is_closed BOOLEAN DEFAULT 0
      )
    ''');

    await db.insert('Users', {
      'username': 'admin',
      'password_hash': 'admin', 
      'full_name': 'System Administrator',
      'role': 'admin',
      'is_active': 1,
      'can_discount': 1,
      'can_see_cost': 1,
      'can_delete_invoice': 1,
      'can_sell_below_cost': 1
    });
  }

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await instance.database;
    return await db.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where,
      List<dynamic> args) async {
    final db = await instance.database;
    return await db.update(table, data, where: where, whereArgs: args);
  }

  Future<int> delete(String table, String where, List<dynamic> args) async {
    final db = await instance.database;
    return await db.delete(table, where: where, whereArgs: args);
  }
}
