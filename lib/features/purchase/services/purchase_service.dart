import '../../../core/database/database_helper.dart';
import '../../../core/models/data_models.dart';

class PurchaseService {
  final dbHelper = DatabaseHelper.instance;

  // 1. هێنانی هەموو مەندوبەکان
  Future<List<Supplier>> getSuppliers() async {
    final db = await dbHelper.database;
    final result = await db.query('Suppliers', where: 'is_deleted = 0');
    return result.map((json) => Supplier.fromMap(json)).toList();
  }

  // 2. زیادکردنی مەندوبی نوێ
  Future<int> addSupplier(String name, String phone) async {
    final db = await dbHelper.database;
    return await db.insert('Suppliers', {'name': name, 'phone': phone});
  }

  // 3. هێنانی دەرمانەکان (بۆ گەڕان لە کاتی کڕین)
  Future<List<Medicine>> searchMedicines(String query) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'Medicines',
      where: 'is_deleted = 0 AND (name_trade LIKE ? OR primary_barcode LIKE ?)',
      whereArgs: ['%$query%', '$query%'],
    );
    return result.map((json) => Medicine.fromMap(json)).toList();
  }

  // 4. سەیڤکردنی وەسڵی کڕین (Transaction)
  // ئەمە هەموو کارەکان بەیەکەوە دەکات، ئەگەر یەکێکیان هەڵە بێت، هەمووی هەڵدەوەشێتەوە
  Future<void> saveInvoice({
    required int supplierId,
    required String refNumber,
    required double totalAmount,
    required double discount,
    required double paidAmount,
    required List<PurchaseItemTemp> items, // ئەو دەرمانانەی لە لیستەکەدان
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      // ئەی: دروستکردنی وەسڵەکە
      final invoiceId = await txn.insert('PurchaseInvoices', {
        'supplier_id': supplierId,
        'invoice_ref_number': refNumber,
        'total_amount': totalAmount,
        'discount': discount,
        'paid_amount': paidAmount,
        'remaining_amount': (totalAmount - discount) - paidAmount,
        'date_time': DateTime.now().toIso8601String(),
      });

      // بی: زیادکردنی قەرز بۆ مەندوب
      final remaining = (totalAmount - discount) - paidAmount;
      if (remaining > 0 || remaining < 0) {
        // قەرزەکە دەخەینە سەر باڵانسی کۆنی مەندوب
        // تێبینی: لێرە زۆر سادەی دەکەینەوە، دەکرێت SQL Query بنووسین بۆ Update
        final supplierData = await txn
            .query('Suppliers', where: 'id = ?', whereArgs: [supplierId]);
        if (supplierData.isNotEmpty) {
          double currentBalance = supplierData.first['balance_iqd'] as double;
          await txn.update(
              'Suppliers', {'balance_iqd': currentBalance + remaining},
              where: 'id = ?', whereArgs: [supplierId]);
        }
      }

      // سی: تێکردنی مەوادەکان و زیادکردنی کۆگا
      for (var item in items) {
        // 1. تۆمار لە PurchaseItems
        // ژمارەی کۆگا (Pack Size * Qty)
        int finalQtyForStock = 0;
        if (item.unitType == 'Packet') {
          finalQtyForStock = item.qtyEntered * item.packSizeOfMedicine;
        } else {
          finalQtyForStock = item.qtyEntered; // Strip
        }

        await txn.insert('PurchaseItems', {
          'invoice_id': invoiceId,
          'medicine_id': item.medicine.id,
          'expiry_date': item.expiryDate,
          'unit_type': item.unitType,
          'quantity_entered': item.qtyEntered,
          'calculated_total_smallest_units': finalQtyForStock,
          'bonus': item.bonus,
          'cost': item.costPrice,
        });

        // 2. زیادکردن بۆ کۆگا (Stocks)
        // پشکنین: ئایا ئەم دەرمانە بەم بەروارە و نرخە هەیە؟
        final stockCheck = await txn.query(
          'Stocks',
          where: 'medicine_id = ? AND expiry_date = ? AND cost_price_pack = ?',
          whereArgs: [item.medicine.id, item.expiryDate, item.costPrice],
        );

        if (stockCheck.isNotEmpty) {
          // ئەگەر هەبوو، تەنها ژمارەکەی زیاد دەکەین
          int currentQty =
              stockCheck.first['total_quantity_smallest_unit'] as int;
          await txn.update(
            'Stocks',
            {
              'total_quantity_smallest_unit': currentQty +
                  finalQtyForStock +
                  (item.bonus *
                      (item.unitType == 'Packet' ? item.packSizeOfMedicine : 1))
            },
            where: 'id = ?',
            whereArgs: [stockCheck.first['id']],
          );
        } else {
          // ئەگەر نەبوو، ڕیزێکی نوێ دروست دەکەین
          await txn.insert('Stocks', {
            'medicine_id': item.medicine.id,
            'expiry_date': item.expiryDate,
            'total_quantity_smallest_unit': finalQtyForStock +
                (item.bonus *
                    (item.unitType == 'Packet' ? item.packSizeOfMedicine : 1)),
            'cost_price_pack': item.costPrice, // گریمانە دەکەین نرخی پاکەتە
            'sell_price_pack': item.sellPrice,
            'sell_price_part':
                item.sellPrice / item.packSizeOfMedicine, // نرخی تاک
            'supplier_id': supplierId,
          });
        }
      }
    });
  }
}

// کڵاسێکی کاتی بۆ ڕاگرتنی داتای ناو سەلەی کڕین پێش سەیڤکردن
class PurchaseItemTemp {
  final Medicine medicine;
  final String expiryDate;
  final String unitType; // Packet or Strip
  final int qtyEntered;
  final int bonus;
  final double costPrice;
  final double sellPrice;
  final int packSizeOfMedicine; // بۆ حیسابات

  PurchaseItemTemp({
    required this.medicine,
    required this.expiryDate,
    required this.unitType,
    required this.qtyEntered,
    this.bonus = 0,
    required this.costPrice,
    required this.sellPrice,
    required this.packSizeOfMedicine,
  });

  // کۆی گشتی پارەی ئەم ڕیزە
  double get totalRow => costPrice * qtyEntered;
}
