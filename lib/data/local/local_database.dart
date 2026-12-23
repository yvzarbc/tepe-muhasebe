import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/app_exception.dart';
import '../models/account_model.dart';
import '../models/expense_model.dart';
import '../models/project_model.dart';
import '../models/quote_model.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._internal();
  static Database? _database;
  LocalDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      final dbPath = await getDatabasesPath();
      _database = await openDatabase(
        join(dbPath, 'tepe_pancur_v2.db'),
        version: 1,
        onCreate: _onCreate,
      );
      return _database!;
    } catch (e) {
      throw LocalDatabaseException('Local SQLite initialization failed', e.toString());
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, account_type TEXT NOT NULL,
        balance REAL NOT NULL, phone TEXT, tax_no TEXT, notes TEXT,
        updated_at TEXT NOT NULL, is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE projects (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, client_name TEXT NOT NULL,
        category TEXT NOT NULL, width_cm REAL NOT NULL, height_cm REAL NOT NULL,
        area_sqm REAL NOT NULL, budget REAL NOT NULL, paid_amount REAL NOT NULL,
        status TEXT NOT NULL, updated_at TEXT NOT NULL, is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL,
        amount REAL NOT NULL, due_date TEXT NOT NULL, is_paid INTEGER NOT NULL DEFAULT 0,
        payment_method TEXT NOT NULL, updated_at TEXT NOT NULL, is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE quotes (
        id TEXT PRIMARY KEY, quote_number TEXT NOT NULL, client_name TEXT NOT NULL,
        item_summary TEXT NOT NULL, total_area_sqm REAL NOT NULL, unit_price_per_sqm REAL NOT NULL,
        vat_rate REAL NOT NULL, grand_total REAL NOT NULL, status TEXT NOT NULL,
        created_at TEXT NOT NULL, updated_at TEXT NOT NULL, is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now();
    final batch = db.batch();
    for (final a in [
      AccountModel(id: 'c1', name: 'Anadolu İnşaat A.Ş.', accountType: 'Musteri', balance: 84500, phone: '0216 555 0101', notes: 'Ataşehir motorlu panjur işi', updatedAt: now),
      AccountModel(id: 'c2', name: 'Marmara Alüminyum Profil', accountType: 'Tedarikci', balance: -36200, phone: '0212 555 0202', notes: 'Isı yalıtımlı profil tedarikçisi', updatedAt: now),
      AccountModel(id: 'c3', name: 'İş Bankası — Tepe Ticari', accountType: 'Banka', balance: 142800, notes: 'Ana Kasa & Banka TL hesabı', updatedAt: now),
      AccountModel(id: 'c4', name: 'Garanti Bonus Business', accountType: 'KrediKarti', balance: -18450, notes: 'Atölye & yakıt kartı', updatedAt: now),
    ]) {
      batch.insert('accounts', a.toLocalMap());
    }
    for (final p in [
      ProjectModel(id: 'p1', title: 'Ataşehir Villa Motorlu Panjur', clientName: 'Anadolu İnşaat A.Ş.', category: 'Panjur', widthCm: 420, heightCm: 240, areaSqm: 10.08, budget: 96000, paidAmount: 60000, status: 'DevamEdiyor', updatedAt: now),
      ProjectModel(id: 'p2', title: 'Kadıköy Mağaza Temperli Cam', clientName: 'Bosphorus Cafe', category: 'Cam', widthCm: 650, heightCm: 310, areaSqm: 20.15, budget: 128500, paidAmount: 128500, status: 'Tamamlandi', updatedAt: now),
      ProjectModel(id: 'p3', title: 'Maltepe Ofis Alüminyum Cephe', clientName: 'Kaya Mimarlık', category: 'Aluminyum', widthCm: 500, heightCm: 280, areaSqm: 14.00, budget: 112000, paidAmount: 25000, status: 'Planlandi', updatedAt: now),
    ]) {
      batch.insert('projects', p.toLocalMap());
    }
    for (final e in [
      ExpenseModel(id: 'e1', title: 'Aralık KDV Beyannamesi', category: 'Vergi-KDV', amount: 24600, dueDate: now.add(const Duration(days: 5)), isPaid: false, paymentMethod: 'Havale/EFT', updatedAt: now),
      ExpenseModel(id: 'e2', title: 'SGK Atölye Prim Ödemesi', category: 'Vergi-SGK', amount: 31400, dueDate: now.add(const Duration(days: 8)), isPaid: false, paymentMethod: 'Havale/EFT', updatedAt: now),
      ExpenseModel(id: 'e3', title: 'Marmara Alüminyum Çek #4081', category: 'Cek', amount: 19500, dueDate: now.add(const Duration(days: 12)), isPaid: false, paymentMethod: 'Cek', updatedAt: now),
      ExpenseModel(id: 'e4', title: '34 TP 2801 Servis Aracı Yakıt & Bakım', category: 'AracGideri', amount: 8400, dueDate: now.subtract(const Duration(days: 2)), isPaid: true, paymentMethod: 'Kredi Karti', updatedAt: now),
      ExpenseModel(id: 'e5', title: 'Atölye Elektrik & Kira', category: 'SirketGideri', amount: 18500, dueDate: now.subtract(const Duration(days: 4)), isPaid: true, paymentMethod: 'Havale/EFT', updatedAt: now),
    ]) {
      batch.insert('expenses', e.toLocalMap());
    }
    for (final q in [
      QuoteModel(id: 'q1', quoteNumber: 'TP-2026-041', clientName: 'Üsküdar Konakları', itemSummary: 'Antrasit Alüminyum Panjur + Somfy Motor (16.5 m²)', totalAreaSqm: 16.5, unitPricePerSqm: 5400, vatRate: 0.20, grandTotal: 106920, status: 'Gonderildi', createdAt: now.subtract(const Duration(days: 2)), updatedAt: now),
      QuoteModel(id: 'q2', quoteNumber: 'TP-2026-042', clientName: 'Pendik Sanayi Deposu', itemSummary: 'Galvaniz Çelik Kepenk Sistemi (28.0 m²)', totalAreaSqm: 28.0, unitPricePerSqm: 4100, vatRate: 0.20, grandTotal: 137760, status: 'Onaylandi', createdAt: now.subtract(const Duration(days: 1)), updatedAt: now),
    ]) {
      batch.insert('quotes', q.toLocalMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table, {String orderBy = 'updated_at DESC'}) async {
    final db = await database;
    return db.query(table, orderBy: orderBy);
  }

  Future<void> upsert(String table, Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteById(String table, String id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getUnsynced(String table) async {
    final db = await database;
    return db.query(table, where: 'is_synced = ?', whereArgs: [0]);
  }

  Future<void> markSynced(String table, String id) async {
    final db = await database;
    await db.update(table, {'is_synced': 1}, where: 'id = ?', whereArgs: [id]);
  }
}
