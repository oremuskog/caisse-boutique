import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/product.dart';
import '../domain/sale.dart';
import '../domain/shop_exception.dart';
import 'shop_store.dart';

/// Stockage SQLite sur le téléphone.
class SqfliteShopStore implements ShopStore {
  SqfliteShopStore._(this._db);

  final Database _db;

  static Future<SqfliteShopStore> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), 'boutique.db');
    final db = await (factory ?? databaseFactory).openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
      ),
    );
    return SqfliteShopStore._(db);
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE,
        price_fcfa INTEGER NOT NULL CHECK (price_fcfa > 0),
        stock INTEGER NOT NULL CHECK (stock >= 0)
      )''');
    await db.execute('''
      CREATE TABLE sales (
        position INTEGER PRIMARY KEY AUTOINCREMENT,
        id TEXT NOT NULL UNIQUE,
        created_at INTEGER NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute('''
      CREATE TABLE sale_lines (
        sale_id TEXT NOT NULL REFERENCES sales(id),
        product_id TEXT NOT NULL REFERENCES products(id),
        product_name TEXT NOT NULL,
        unit_price_fcfa INTEGER NOT NULL,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        PRIMARY KEY (sale_id, product_id)
      )''');
  }

  Future<void> close() => _db.close();

  @override
  Future<List<Product>> products() async {
    final rows = await _db.query('products', orderBy: 'name');
    return [
      for (final row in rows)
        Product(
          id: row['id'] as String,
          name: row['name'] as String,
          priceFcfa: row['price_fcfa'] as int,
          stock: row['stock'] as int,
        ),
    ];
  }

  @override
  Future<void> addProduct(Product product) async {
    try {
      await _db.insert('products', {
        'id': product.id,
        'name': product.name,
        'price_fcfa': product.priceFcfa,
        'stock': product.stock,
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw DuplicateProductException(product.name);
      }
      rethrow;
    }
  }

  @override
  Future<void> addStock(String productId, int quantity) async {
    if (quantity <= 0) {
      throw const InvalidInputException('La quantité doit être positive');
    }
    final updated = await _db.rawUpdate(
      'UPDATE products SET stock = stock + ? WHERE id = ?',
      [quantity, productId],
    );
    if (updated == 0) throw const InvalidInputException('Produit inconnu');
  }

  @override
  Future<void> recordSale(Sale sale) => _db.transaction((txn) async {
        await txn.insert('sales', {
          'id': sale.id,
          'created_at': sale.createdAt.millisecondsSinceEpoch,
          'synced': sale.synced ? 1 : 0,
        });
        for (final line in sale.lines) {
          // La condition sur le stock est dans la requête : aucune ligne
          // modifiée signifie stock insuffisant, et l'exception annule tout.
          final updated = await txn.rawUpdate(
            'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
            [line.quantity, line.productId, line.quantity],
          );
          if (updated == 0) {
            throw InsufficientStockException(line.productName);
          }
          await txn.insert('sale_lines', {
            'sale_id': sale.id,
            'product_id': line.productId,
            'product_name': line.productName,
            'unit_price_fcfa': line.unitPriceFcfa,
            'quantity': line.quantity,
          });
        }
      });

  @override
  Future<List<Sale>> sales() => _readSales(orderBy: 'position DESC');

  @override
  Future<List<Sale>> pendingSales() =>
      _readSales(where: 'synced = 0', orderBy: 'position ASC');

  Future<List<Sale>> _readSales({String? where, required String orderBy}) =>
      // Une seule transaction pour lire un état cohérent des deux tables.
      _db.transaction((txn) async {
        final saleRows =
            await txn.query('sales', where: where, orderBy: orderBy);
        final lineRows = await txn.query('sale_lines', orderBy: 'rowid');
        final linesBySale = <String, List<SaleLine>>{};
        for (final row in lineRows) {
          linesBySale.putIfAbsent(row['sale_id'] as String, () => []).add(
                SaleLine(
                  productId: row['product_id'] as String,
                  productName: row['product_name'] as String,
                  unitPriceFcfa: row['unit_price_fcfa'] as int,
                  quantity: row['quantity'] as int,
                ),
              );
        }
        return [
          for (final row in saleRows)
            Sale(
              id: row['id'] as String,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                row['created_at'] as int,
              ),
              lines: linesBySale[row['id']] ?? const [],
              synced: row['synced'] == 1,
            ),
        ];
      });

  @override
  Future<void> markSynced(String saleId) => _db.update(
        'sales',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [saleId],
      );
}
