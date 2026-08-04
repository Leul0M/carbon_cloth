import 'dart:io';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    final isDesktop = Platform.isLinux || Platform.isMacOS || Platform.isWindows;

    if (isTest || isDesktop) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (isTest) {
      path = inMemoryDatabasePath;
    } else {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      path = join(documentsDirectory.path, 'carbon_cloth.db');
    }

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        title TEXT,
        category TEXT,
        price REAL,
        rating REAL,
        reviewsCount INTEGER,
        imageUrl TEXT,
        carbonImpact TEXT,
        carbonImpactBadge TEXT,
        description TEXT,
        tags TEXT,
        detailImages TEXT,
        isCarbonNeutral INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE cart (
        product_id TEXT,
        size TEXT,
        quantity INTEGER,
        PRIMARY KEY (product_id, size)
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        username TEXT PRIMARY KEY,
        email TEXT,
        password TEXT,
        firstName TEXT,
        lastName TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE session (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          username TEXT PRIMARY KEY,
          email TEXT,
          password TEXT,
          firstName TEXT,
          lastName TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS session (
          key TEXT PRIMARY KEY,
          value TEXT
        )
      ''');
    }
  }

  // ─── Products Operations ───────────────────────────────────────────────────

  static Future<void> saveProducts(List<Product> products) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final product in products) {
        await txn.insert(
          'products',
          {
            'id': product.id,
            'title': product.title,
            'category': product.category,
            'price': product.price,
            'rating': product.rating,
            'reviewsCount': product.reviewsCount,
            'imageUrl': product.imageUrl,
            'carbonImpact': product.carbonImpact,
            'carbonImpactBadge': product.carbonImpactBadge,
            'description': product.description,
            'tags': jsonEncode(product.tags),
            'detailImages': jsonEncode(product.detailImages),
            'isCarbonNeutral': product.isCarbonNeutral ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  static Future<List<Product>> getProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    
    return List.generate(maps.length, (i) {
      final row = maps[i];
      return Product(
        id: row['id'] as String,
        title: row['title'] as String,
        category: row['category'] as String,
        price: (row['price'] as num).toDouble(),
        rating: (row['rating'] as num).toDouble(),
        reviewsCount: row['reviewsCount'] as int,
        imageUrl: row['imageUrl'] as String,
        carbonImpact: row['carbonImpact'] as String,
        carbonImpactBadge: row['carbonImpactBadge'] as String,
        description: row['description'] as String,
        tags: List<String>.from(jsonDecode(row['tags'] as String)),
        detailImages: List<String>.from(jsonDecode(row['detailImages'] as String)),
        isCarbonNeutral: (row['isCarbonNeutral'] as int) == 1,
      );
    });
  }

  // ─── Cart Operations ───────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getCartWithProducts() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT c.product_id, c.size, c.quantity, p.title, p.category, p.price, p.rating, p.reviewsCount, p.imageUrl, p.carbonImpact, p.carbonImpactBadge, p.description, p.tags, p.detailImages, p.isCarbonNeutral
      FROM cart c
      INNER JOIN products p ON c.product_id = p.id
    ''');
  }

  static Future<void> saveCartItem(String productId, String size, int qty) async {
    final db = await database;
    await db.insert(
      'cart',
      {
        'product_id': productId,
        'size': size,
        'quantity': qty,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> removeCartItem(String productId, String size) async {
    final db = await database;
    await db.delete(
      'cart',
      where: 'product_id = ? AND size = ?',
      whereArgs: [productId, size],
    );
  }

  static Future<void> updateCartItemQty(String productId, String size, int qty) async {
    final db = await database;
    await db.update(
      'cart',
      {'quantity': qty},
      where: 'product_id = ? AND size = ?',
      whereArgs: [productId, size],
    );
  }

  static Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  // ─── Auth Operations ────────────────────────────────────────────────────────

  static Future<void> saveLocalUser(
    String username,
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    final db = await database;
    await db.insert(
      'users',
      {
        'username': username,
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getLocalUser(String username) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first;
  }

  static Future<void> saveSession(String sessionJson) async {
    final db = await database;
    await db.insert(
      'session',
      {
        'key': 'user',
        'value': sessionJson,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<String?> getSession() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'session',
      where: 'key = ?',
      whereArgs: ['user'],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }

  static Future<void> clearSession() async {
    final db = await database;
    await db.delete(
      'session',
      where: 'key = ?',
      whereArgs: ['user'],
    );
  }
}
