import '../../../core/models/data_models.dart';
import '../../../core/database/database_helper.dart';

class FinanceService {
  final _db = DatabaseHelper.instance;

  Future<Map<String, double>> getDailySummary() async {
    final db = await _db.database;
    final salesResult = await db.rawQuery(
        "SELECT SUM(final_amount) as total FROM SalesInvoices WHERE date(date_time) = date('now')");
    final purchasesResult = await db.rawQuery(
        "SELECT SUM(paid_amount) as total FROM PurchaseInvoices WHERE date(date_time) = date('now')");
    final expensesResult = await db.rawQuery(
        "SELECT SUM(amount) as total FROM Expenses WHERE date(date) = date('now')");

    final sales = (salesResult.first['total'] as num?)?.toDouble() ?? 0.0;
    final purchases =
        (purchasesResult.first['total'] as num?)?.toDouble() ?? 0.0;
    final expenses = (expensesResult.first['total'] as num?)?.toDouble() ?? 0.0;

    return {
      'sales': sales,
      'purchases': purchases,
      'expenses': expenses,
      'net_cash': sales - purchases - expenses,
    };
  }

  Future<List<Map<String, dynamic>>> getRecentExpenses() async {
    final db = await _db.database;
    return await db.query('Expenses', orderBy: 'date DESC', limit: 50);
  }

  Future<void> addExpense(String category, double amount, String? note) async {
    final db = await _db.database;
    await db.insert('Expenses', {
      'category': category,
      'amount': amount,
      'note': note,
      'date': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Supplier>> getSuppliersWithDebt() async {
    final db = await _db.database;
    final maps = await db.query('Suppliers', where: 'balance_iqd < 0');
    return maps.map((e) => Supplier.fromMap(e)).toList();
  }

  Future<void> paySupplierDebt(int supplierId, double amount) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.insert('SupplierPayments', {
        'supplier_id': supplierId,
        'amount': amount,
        'date': DateTime.now().toIso8601String(),
        'notes': 'Debt Payment'
      });
      await txn.rawUpdate(
          'UPDATE Suppliers SET balance_iqd = balance_iqd + ? WHERE id = ?',
          [amount, supplierId]);
    });
  }
}
