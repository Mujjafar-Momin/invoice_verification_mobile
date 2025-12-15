import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppLocalStorage {
  AppLocalStorage._internal();

  static final AppLocalStorage instance = AppLocalStorage._internal();

  late final Future<Database> _dbFuture = _initDb();

  /// Initialize the database once
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'invoice_products.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE products (
          product_id TEXT PRIMARY KEY,
          invoice_id TEXT,
          product_name TEXT,
          batch_number TEXT,
          expiry_date TEXT,
          mfg_date TEXT,
          mrp REAL,
          actual_qty REAL,
          scanned_qty REAL,
          shipper_uom REAL,
          box_uom REAL,
          strip_uom REAL,
          division TEXT,
          barcode1 TEXT,
          barcode2 TEXT,
          optional1 TEXT,
          optional2 TEXT,
          package_type TEXT,
          scan_status TEXT,
          is_updated INTEGER DEFAULT 0,
          manually_added INTEGER DEFAULT 0,
          fuzzy_added INTEGER DEFAULT 0
        )
      ''');

        await db.execute('''
        CREATE TABLE invoices (
          invoice_id TEXT PRIMARY KEY,
          invoice_no TEXT,
          invoice_date TEXT,
          priority TEXT,
          timestamp INTEGER,
          status TEXT
        )
      ''');

        await db.execute('''
        CREATE TABLE transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          invoice_product_id TEXT,
          operation_type TEXT,
          scan_status TEXT,
          operation_status TEXT,
          timestamp INTEGER,
          is_synced INTEGER DEFAULT 0
        )
      ''');
      },
    );
  }

  /// Get the database instance
  Future<Database> get _db async => _dbFuture;

  /// Insert a single invoice
  Future<void> insertInvoice(ResInvoice invoice) async {
    await (await _db).insert('invoices', invoice.toJsonForDb(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Insert multiple products with invoiceId
  Future<void> insertProducts(List<ResInvoiceProduct> products, String invoiceId) async {
    final db = await _db;
    final batch = db.batch();
    for (final product in products) {
      batch.insert('products', {
        ...product.toJson(),
        'invoice_id': invoiceId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  /// Insert a transaction log
  Future<void> insertTransaction(ReqTransaction item) async {
    try {
      final db = await _db;
      await db.insert('transactions', item.toStoreJson());
    } on Exception catch (e) {
      AppLogger.print('insertTransaction()-> Error --> $e');
    }
  }

  /// Get transactions
  Future<List<ReqTransaction>> getAllTransactions() async {
    final db = await _db;
    final rows = await db.query('transactions');
    return rows.map(ReqTransaction.fromJson).toList();
  }

  /// Mark transactions as synced
  Future<void> markAllSynced() async {
    final db = await _db;
    await db.update('transactions', {"is_synced": 1}, where: 'is_synced = 0');
  }

  /// Count total products
  Future<int> countProducts() async {
    final db = await _db;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM products');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get all products
  Future<List<ResInvoiceProduct>> getAllProducts() async {
    final db = await _db;
    final result = await db.query('products');
    return result.map(ResInvoiceProduct.fromJson).toList();
  }

  /// Get products by invoice
  Future<List<ResInvoiceProduct>> getProductsByInvoice(String invoiceId) async {
    final db = await _db;
    final result = await db.query('products', where: 'invoice_id = ?', whereArgs: [invoiceId]);
    return result.map(ResInvoiceProduct.fromJson).toList();
  }

  /// Get product by product ID
  Future<ResInvoiceProduct?> getProductsByProductId(String productId) async {
    final db = await _db;
    final result = await db.query('products', where: 'product_id = ?', whereArgs: [productId], limit: 1);
    if (result.isEmpty) return null;
    return ResInvoiceProduct.fromJson(result.first);
  }

  /// Get invoice by ID
  Future<ResInvoice> getInvoice(String invoiceId) async {
    final db = await _db;
    final result = await db.query('invoices', where: 'invoice_id = ?', whereArgs: [invoiceId]);
    return result.isNotEmpty ? ResInvoice.fromJson(result.first) : ResInvoice.empty();
  }

  /// Search products by name or batch number
  Future<List<ResInvoiceProduct>> searchProducts(String query) async {
    final db = await _db;
    final result = await db.query(
      'products',
      where: 'product_name LIKE ? OR batch_number LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return result.map(ResInvoiceProduct.fromJson).toList();
  }

  /// Update scanned quantity of a product
  Future<void> updateScannedQty(String productId, num scannedQty) async {
    final db = await _db;

    await db.update(
      'products',
      {'scanned_qty': scannedQty, 'is_updated': 1},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  /// Update product id
  Future<bool> updateProductId({required String oldId, required String newId}) async {
    final db = await _db;

    try {
      final count = await db.update(
        'products',
        {'product_id': newId, 'is_updated': 1},
        where: 'product_id = ?',
        whereArgs: [oldId],
      );

      return count > 0;
    } catch (e) {
      AppLogger.print('Update failed: $e');
      return false;
    }
  }

  /// Update status of a product
  Future<void> updateStatus(String productId, String status) async {
    final db = await _db;

    await db.update(
      'products',
      {'scan_status': status, 'is_updated': 1},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  /// Update status of a product
  Future<List<ResInvoiceProduct>> getById(String productId) async {
    try {
      final db = await _db;
      final result = await db.query('products', where: 'product_id = ?', whereArgs: [productId]);
      return result.map(ResInvoiceProduct.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  /// Update entire product record based on product_id
  Future<void> updateProduct(ResInvoiceProduct product) async {
    final db = await _db;

    await db.update('products', product.toJson(), where: 'product_id = ?', whereArgs: [product.productId]);
  }

  /// Insert or update product record based on product_id
  Future<void> insertProduct(ResInvoiceProduct product) async {
    final db = await _db;

    await db.insert('products', product.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Update entire product record based on product_id
  Future<void> deleteProduct(ResInvoiceProduct product) async {
    final db = await _db;

    await db.delete('products', where: 'product_id = ?', whereArgs: [product.productId]);
  }

  /// Clear products for a specific invoice
  Future<void> clearProductsByInvoice(String invoiceId) async {
    await (await _db).delete('products', where: 'invoice_id = ?', whereArgs: [invoiceId]);
  }

  /// Clear all products and invoices
  Future<void> clearProducts() async {
    final db = await _db;
    await db.delete('products');
    await db.delete('invoices');
    await db.delete('transactions');
  }

  /// Search product by parameters with strict + fallback logic
  Future<List<ResInvoiceProduct>> searchProductByParams({
    required String batchNumber,
    String? expiryDate,
    String? mfgDate,
    String? mrp,
    String? barcode1,
    String? barcode2,
  }) async {
    final stopwatch = Stopwatch()..start();
    AppLogger.print("Search:: START batch=$batchNumber mrp=$mrp exp=$expiryDate mfg=$mfgDate");
    List<ResInvoiceProduct> result;

    /// CASE 1: batchNumber IS NOT EMPTY
    if (batchNumber.isNotEmpty) {
      AppLogger.print("Search:: 1 → Searching with BATCH");
      result = await _searchWithBatch(batchNumber: batchNumber, mrp: mrp, expiryDate: expiryDate, mfgDate: mfgDate);
    } else {
      /// CASE 2: batchNumber IS EMPTY
      AppLogger.print("Search:: 2 → Searching WITHOUT batch");
      result = await searchWithoutBatch(mrp: mrp, expiryDate: expiryDate, mfgDate: mfgDate);
    }

    stopwatch.stop();
    AppLogger.print("Search:: END → result_count=${result.length} | time=${stopwatch.elapsedMilliseconds} ms");

    return result;
  }

  Future<List<ResInvoiceProduct>> _searchWithBatch({
    required String batchNumber,
    required String? mrp,
    required String? expiryDate,
    required String? mfgDate,
  }) async {
    final db = await _db;
    AppLogger.print("BatchSearch:: Searching batch=$batchNumber");

    List<Map<String, dynamic>> batchResults = await db.query(
      'products',
      where: 'UPPER(batch_number) = UPPER(?)',
      whereArgs: [batchNumber],
    );

    AppLogger.print("BatchSearch:: batch-results =>${batchResults.length}");

    if (batchResults.length == 1) {
      AppLogger.print("BatchSearch:: EXACT batch match found");
      return batchResults.map(ResInvoiceProduct.fromJson).toList();
    }

    if (batchResults.isNotEmpty) {
      /// ---- MRP Filter ----
      final mrpFiltered = _filterByMrp(batchResults, mrp);
      AppLogger.print("BatchSearch:: MRP filter → ${mrpFiltered.length}");

      if (mrpFiltered.length == 1) return mrpFiltered.map(ResInvoiceProduct.fromJson).toList();

      if (mrpFiltered.isNotEmpty) {
        /// ---- Expiry Filter ----
        final expiryFiltered = _filterByExpiry(mrpFiltered, expiryDate);
        AppLogger.print("BatchSearch:: EXPIRY filter → ${expiryFiltered.length}");

        if (expiryFiltered.length == 1) return expiryFiltered.map(ResInvoiceProduct.fromJson).toList();

        if (expiryFiltered.isEmpty) {
          AppLogger.print("BatchSearch:: Expiry empty → fallback to MRP list");
          return mrpFiltered.map(ResInvoiceProduct.fromJson).toList();
        }

        return expiryFiltered.map(ResInvoiceProduct.fromJson).toList();
      }

      AppLogger.print("BatchSearch:: MRP empty → fallback to batch list");
      return batchResults.map(ResInvoiceProduct.fromJson).toList();
    }

    AppLogger.print("BatchSearch:: NO results");
    return [];
  }

  Future<List<ResInvoiceProduct>> searchWithoutBatch({
    required String? mrp,
    required String? expiryDate,
    required String? mfgDate,
  }) async {
    final db = await _db;
    AppLogger.print("NoBatchSearch:: Fetching all products...");

    List<Map<String, dynamic>> results = await db.query('products');
    AppLogger.print("NoBatchSearch:: total_products=${results.length}");

    if (results.isEmpty) return [];

    /// STEP 1: MRP
    final mrpFiltered = _filterByMrp(results, mrp);
    AppLogger.print("NoBatchSearch:: MRP filter → ${mrpFiltered.length}");
    if (mrpFiltered.length == 1) return mrpFiltered.map(ResInvoiceProduct.fromJson).toList();

    if (mrpFiltered.isNotEmpty) {
      /// STEP 2: EXPIRY
      final expiryFiltered = _filterByExpiry(mrpFiltered, expiryDate);
      AppLogger.print("NoBatchSearch:: EXPIRY filter → ${expiryFiltered.length}");

      if (expiryFiltered.length == 1) return expiryFiltered.map(ResInvoiceProduct.fromJson).toList();

      if (expiryFiltered.isNotEmpty) {
        /// STEP 3: MFG
        final mfgFiltered = _filterByMfg(expiryFiltered, mfgDate);
        AppLogger.print("NoBatchSearch:: MFG filter → ${mfgFiltered.length}");

        if (mfgFiltered.length == 1) return mfgFiltered.map(ResInvoiceProduct.fromJson).toList();

        if (mfgFiltered.isEmpty) {
          AppLogger.print("NoBatchSearch:: MFG empty → fallback to EXPIRY");
          return expiryFiltered.map(ResInvoiceProduct.fromJson).toList();
        }

        return mfgFiltered.map(ResInvoiceProduct.fromJson).toList();
      }

      AppLogger.print("NoBatchSearch:: Expiry empty → fallback to MRP");
      return mrpFiltered.map(ResInvoiceProduct.fromJson).toList();
    }

    AppLogger.print("NoBatchSearch:: All filters empty");
    return [];
  }

  /// ----------------------------------------------------------
  /// FUZZY SEARCH — Batch Only
  /// ----------------------------------------------------------
  Future<List<ResInvoiceProduct>> fuzzySearchByBatch(String batchNumber) async {
    final db = await _db;

    if (batchNumber.trim().isEmpty) return [];

    // Get all distinct batch numbers
    final allBatches = await db.rawQuery('SELECT DISTINCT batch_number FROM products');

    final List<String> matched = [];

    for (var row in allBatches) {
      final candidate = (row['batch_number'] ?? '').toString();
      if (candidate.length < 3) continue;

      final score = _similarity(batchNumber, candidate);

      if (score >= 80) {
        matched.add(candidate);
      }
    }

    if (matched.isEmpty) return [];

    final placeholders = List.filled(matched.length, '?').join(',');

    final results = await db.query('products', where: 'batch_number IN ($placeholders)', whereArgs: matched);

    return results.map(ResInvoiceProduct.fromJson).toList();
  }

  /// ----------------------------------------------------------
  /// STRING/ SIMILARITY (Levenshtein %)
  /// ----------------------------------------------------------
  double _similarity(String s1, String s2) {
    if (s1.isEmpty || s2.isEmpty) return 0;

    final distance = _levenshteinDistance(s1.toLowerCase(), s2.toLowerCase());
    final maxLen = s1.length > s2.length ? s1.length : s2.length;

    if (maxLen == 0) return 100;

    final score = ((1 - distance / maxLen) * 100);
    return score.clamp(0, 100);
  }

  /// ----------------------------------------------------------
  /// LEVENSHTEIN DISTANCE
  /// ----------------------------------------------------------
  int _levenshteinDistance(String a, String b) {
    final lenA = a.length;
    final lenB = b.length;

    List<List<int>> dp = List.generate(lenA + 1, (_) => List.filled(lenB + 1, 0));

    for (int i = 0; i <= lenA; i++) dp[i][0] = i;
    for (int j = 0; j <= lenB; j++) dp[0][j] = j;

    for (int i = 1; i <= lenA; i++) {
      for (int j = 1; j <= lenB; j++) {
        final cost = (a[i - 1] == b[j - 1]) ? 0 : 1;

        dp[i][j] = [
          dp[i - 1][j] + 1, // deletion
          dp[i][j - 1] + 1, // insertion
          dp[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return dp[lenA][lenB];
  }

  ///  FILTER FUNCTION
  List<Map<String, dynamic>> _filterByMrp(List<Map<String, dynamic>> list, String? mrp) {
    if (mrp == null || mrp.isEmpty) return list;

    final target = double.tryParse(mrp);
    if (target == null) return list;

    return list.where((item) {
      final productMrp = double.tryParse(item['mrp']?.toString() ?? '') ?? 0;
      return productMrp >= (target - 1) && productMrp <= (target + 1);
    }).toList();
  }

  List<Map<String, dynamic>> _filterByExpiry(List<Map<String, dynamic>> list, String? expiry) {
    if (expiry == null || expiry.isEmpty) return list;

    final target = normalizeToMonthYear(expiry);
    if (target == null) return list;

    return list.where((item) {
      final productExpiry = normalizeToMonthYear(item['expiry_date']?.toString());
      return productExpiry == target;
    }).toList();
  }

  List<Map<String, dynamic>> _filterByMfg(List<Map<String, dynamic>> list, String? mfg) {
    if (mfg == null || mfg.isEmpty) return list;

    final target = normalizeToMonthYear(mfg);
    if (target == null) return list;

    return list.where((item) {
      final productMfg = normalizeToMonthYear(item['mfg_date']?.toString());
      return productMfg == target;
    }).toList();
  }

  ///  DATE NORMALIZATION
  String? normalizeToMonthYear(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;

    try {
      final dt = DateFormat('dd-MM-yyyy').parseStrict(dateStr);
      return DateFormat('MM-yyyy').format(dt);
    } catch (_) {
      return null;
    }
  }
}
