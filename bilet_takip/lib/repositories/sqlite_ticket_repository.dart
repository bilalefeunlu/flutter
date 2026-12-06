import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/ticket_sale.dart';
import 'ticket_repository.dart';

class SqliteTicketRepository implements TicketRepository {
  SqliteTicketRepository(this._db);

  final Database _db;

  static Future<SqliteTicketRepository> open() async {
    final directory = await getDatabasesPath();
    final db = await openDatabase(
      p.join(directory, 'bilet_takip.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sales (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            customer_key TEXT NOT NULL,
            referral TEXT,
            referral_key TEXT,
            contact TEXT,
            gender TEXT NOT NULL,
            price REAL NOT NULL,
            quantity INTEGER NOT NULL,
            event_type TEXT,
            payment_status TEXT NOT NULL,
            collected_amount REAL NOT NULL,
            sold_at INTEGER NOT NULL,
            notes TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_sales_customer ON sales(customer_key)',
        );
        await db.execute(
          'CREATE INDEX idx_sales_referral ON sales(referral_key)',
        );
        await db.execute('CREATE INDEX idx_sales_sold_at ON sales(sold_at)');
      },
    );
    return SqliteTicketRepository(db);
  }

  @override
  Future<List<TicketSale>> getAll() async {
    final rows = await _db.query('sales', orderBy: 'sold_at DESC, id DESC');
    return rows.map(TicketSale.fromRow).toList(growable: false);
  }

  @override
  Future<TicketSale> insert(TicketSale sale) async {
    final normalized = sale.normalized();
    final id = await _db.insert('sales', normalized.toRow());
    return normalized.withId(id);
  }

  @override
  Future<void> update(TicketSale sale) async {
    final id = sale.id;
    if (id == null) {
      throw StateError('Güncellenecek satışın kimliği yok.');
    }
    final count = await _db.update(
      'sales',
      sale.normalized().toRow(),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw StateError('Satış bulunamadı.');
    }
  }

  @override
  Future<void> delete(int id) async {
    final count = await _db.delete('sales', where: 'id = ?', whereArgs: [id]);
    if (count == 0) {
      throw StateError('Satış bulunamadı.');
    }
  }
}
