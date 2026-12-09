import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';

/// Local SQLite database that stores the shopping cart of each user.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'ecommerce.db';
  static const _dbVersion = 1;
  static const table = 'cart_items';

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      join(dir, _dbName),
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            price REAL NOT NULL,
            image TEXT,
            quantity INTEGER NOT NULL,
            UNIQUE(user_id, product_id)
          )
        ''');
      },
    );
  }

  Future<List<CartItem>> getCart(int userId) async {
    final db = await database;
    final rows = await db.query(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );
    return rows.map(CartItem.fromMap).toList();
  }

  Future<CartItem?> getItem(int userId, int productId) async {
    final db = await database;
    final rows = await db.query(
      table,
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
      limit: 1,
    );
    return rows.isEmpty ? null : CartItem.fromMap(rows.first);
  }

  Future<int> insert(CartItem item) async {
    final db = await database;
    return db.insert(table, item.toMap());
  }

  Future<void> updateQuantity(int userId, int productId, int quantity) async {
    final db = await database;
    await db.update(
      table,
      {'quantity': quantity},
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
  }

  Future<void> delete(int userId, int productId) async {
    final db = await database;
    await db.delete(
      table,
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
  }

  Future<void> clear(int userId) async {
    final db = await database;
    await db.delete(table, where: 'user_id = ?', whereArgs: [userId]);
  }
}
