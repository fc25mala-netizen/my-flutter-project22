import '../../../core/database/database_helper.dart';
import '../../../core/models/data_models.dart';

class TransferService {
  final dbHelper = DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> getOtherBranches() async {
    return [
      {'id': 2, 'name': 'لقی دووەم - ڕەحیماوا'},
      {'id': 3, 'name': 'لقی سێیەم - ئازادی'},
    ];
  }

  Future<List<Map<String, dynamic>>> getTransferHistory() async {
    final db = await dbHelper.database;
    return await db.query('Transfers', orderBy: 'date_time DESC');
  }

  Future<void> createTransfer({
    required int toBranchId,
    required List<TransferItemTemp> items,
    required String note,
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      final totalCost = items.fold<double>(
          0.0, (sum, item) => sum + (item.costPrice * item.qty));

      final transferId = await txn.insert('Transfers', {
        'from_branch_id': 1,
        'to_branch_id': toBranchId,
        'date_time': DateTime.now().toIso8601String(),
        'status': 'PENDING',
        'note': note,
        'total_cost_value': totalCost,
      });

      for (var item in items) {
        await txn.insert('TransferItems', {
          'transfer_id': transferId,
          'medicine_id': item.medicine.id,
          'stock_id': item.stockId,
          'quantity': item.qty,
          'cost_at_transfer': item.costPrice,
        });

        await txn.rawUpdate('''
          UPDATE Stocks 
          SET total_quantity_smallest_unit = total_quantity_smallest_unit - ? 
          WHERE id = ?
        ''', [item.qty, item.stockId]);
      }
    });
  }

  Future<void> markAsReceived(int transferId) async {
    final db = await dbHelper.database;
    await db.update(
      'Transfers',
      {'status': 'RECEIVED'},
      where: 'id = ?',
      whereArgs: [transferId],
    );
  }
}

class TransferItemTemp {
  final Medicine medicine;
  final int stockId;
  final int qty;
  final double costPrice;

  TransferItemTemp({
    required this.medicine,
    required this.stockId,
    required this.qty,
    required this.costPrice,
  });
}
