import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('sales.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(path, version: 4, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        cost_price REAL,
        selling_price REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_session(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        area TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE sales_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER,
        product_id INTEGER,
        quantity_taken INTEGER,
        quantity_sold INTEGER
      )
    ''');
  }

  // ================= PRODUCTS =================

  Future<int> insertProduct(Map<String, dynamic> row) async {
    final db = await instance.database;
    return db.insert('products', row);
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await instance.database;
    return db.query('products');
  }

  // ================= SESSION =================

  Future<int> createSession(String date, String area) async {
    final db = await instance.database;
    return db.insert('sales_session', {'date': date, 'area': area});
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    final db = await instance.database;
    return db.query('sales_session', orderBy: 'id DESC');
  }

  // ================= SALES ITEMS =================

  Future<void> insertSalesItem(
    int sessionId,
    int productId,
    int qtyTaken,
  ) async {
    final db = await instance.database;

    await db.insert('sales_items', {
      'session_id': sessionId,
      'product_id': productId,
      'quantity_taken': qtyTaken,
      'quantity_sold': 0,
    });
  }

  Future<void> updateSoldQty(int sessionId, int productId, int soldQty) async {
    final db = await instance.database;

    await db.update(
      'sales_items',
      {'quantity_sold': soldQty},
      where: 'session_id = ? AND product_id = ?',
      whereArgs: [sessionId, productId],
    );
  }

  Future<List<Map<String, dynamic>>> getSessionItems(int sessionId) async {
    final db = await instance.database;

    return db.rawQuery(
      '''
      SELECT 
        sales_items.*, 
        products.name,
        products.cost_price,
        products.selling_price
      FROM sales_items
      JOIN products 
        ON sales_items.product_id = products.id
      WHERE session_id = ?
    ''',
      [sessionId],
    );
  }

  Future<double> getSessionProfit(int sessionId) async {
    final db = await instance.database;

    final result = await db.rawQuery(
      '''
      SELECT 
        SUM((products.selling_price - products.cost_price) 
            * sales_items.quantity_sold) as total_profit
      FROM sales_items
      JOIN products 
        ON sales_items.product_id = products.id
      WHERE sales_items.session_id = ?
    ''',
      [sessionId],
    );

    final value = result.first['total_profit'];

    if (value == null) return 0.0;

    return (value as num).toDouble();
  }
}
