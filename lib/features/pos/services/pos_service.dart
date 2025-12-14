import '../../../core/database/database_helper.dart';
import '../../../core/models/data_models.dart';

class PosService {
  final dbHelper = DatabaseHelper.instance;

  // 1. هێنانی ئەو دەرمانانەی کە لە کۆگا ماون (Stock > 0)
  // تێبینی: ئێمە Group By دەکەین چونکە ڕەنگە دەرمانێک ٣ وەجبەی جیاوازی هەبێت
  // لێرە ئێمە هەموو وەجبەکان دەهێنین تا کاشێر بتوانێت هەڵیبژێرێت
  Future<List<Stock>> getAvailableStocks() async {
    final db = await dbHelper.database;

    // JOIN دەکەین بۆ ئەوەی ناوی دەرمانەکەش بزانین
    final result = await db.rawQuery('''
      SELECT Stocks.*, 
             Medicines.name_trade, 
             Medicines.primary_barcode, 
             Medicines.pack_size
      FROM Stocks
      INNER JOIN Medicines ON Stocks.medicine_id = Medicines.id
      WHERE Stocks.total_quantity_smallest_unit > 0
      ORDER BY Stocks.expiry_date ASC
    ''');

    // تێبینی: دەبێت کڵاسی Stock کەمێک دەستکاری بکەین بۆ ئەوەی (Name) وەربگرێت
    // یان لێرە دەیکەین بە مۆدێلێکی تایبەت (StockItemDisplay)
    return result.map((json) => Stock.fromMap(json)).toList();
  }

  // 2. گەڕان بەپێی بارکۆد یان ناو
  Future<List<Stock>> searchStock(String query) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT Stocks.*, Medicines.name_trade, Medicines.primary_barcode
      FROM Stocks
      INNER JOIN Medicines ON Stocks.medicine_id = Medicines.id
      WHERE Stocks.total_quantity_smallest_unit > 0 
        AND (Medicines.name_trade LIKE ? OR Medicines.primary_barcode LIKE ?)
      ORDER BY Stocks.expiry_date ASC
    ''', ['%$query%', '$query%']);

    return result.map((json) => Stock.fromMap(json)).toList();
  }

  // 3. سەیڤکردنی فرۆشتن (Sale Transaction)
  Future<void> saveSale({
    required double totalAmount,
    required double discount,
    required List<SaleItemTemp> items, // ئایتمەکانی ناو سەبەتە
  }) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      // A. دروستکردنی وەسڵ
      final invoiceId = await txn.insert('SalesInvoices', {
        'total_amount': totalAmount,
        'discount_amount': discount,
        'final_amount': totalAmount - discount,
        'date_time': DateTime.now().toIso8601String(),
        'status': 'COMPLETED',
        'is_synced': 0,
      });

      // B. سەیڤکردنی دەرمانەکان و کەمکردنەوە لە کۆگا
      for (var item in items) {
        // 1. تۆمارکردنی فرۆشتن
        await txn.insert('SaleItems', {
          'invoice_id': invoiceId,
          'stock_id': item.stock.id,
          'medicine_id': item.stock.medicineId,
          'unit_type': item.unitType, // Packet or Strip
          'quantity_entered': item.qty,
          'price_sold': item.priceSold,
          'total_row': item.priceSold * item.qty,
        });

        // 2. کەمکردنەوە لە کۆگا
        // دەبێت بزانین چەند دانە (Smallest Unit) کەم دەکەینەوە
        int qtyToDeduct = 0;

        // بۆ ئەوەی Pack Size بزانین، دەبێت جارێکی تر بانگی بکەین یان لە Stock هەبێت
        // لێرە گریمانە دەکەین لەناو Stock هەیە یان Query دەکەین
        final medData = await txn.query('Medicines',
            where: 'id = ?', whereArgs: [item.stock.medicineId]);
        int packSize = 1;
        if (medData.isNotEmpty) {
          packSize = medData.first['pack_size'] as int;
        }

        if (item.unitType == 'Packet') {
          qtyToDeduct = item.qty * packSize;
        } else {
          qtyToDeduct = item.qty; // Strip/Piece
        }

        // نوێکردنەوەی کۆگا
        await txn.rawUpdate('''
          UPDATE Stocks 
          SET total_quantity_smallest_unit = total_quantity_smallest_unit - ? 
          WHERE id = ?
        ''', [qtyToDeduct, item.stock.id]);
      }
    });
  }
}

// کڵاسی یاریدەدەر بۆ سەبەتەی فرۆشتن (Cart Item)
class SaleItemTemp {
  final Stock stock; // دەبێت زانیاری Medicineـی تێدا بێت
  final String nameTrade; // زیادکرا
  final String unitType; // 'Packet' or 'Strip'
  int qty;
  double priceSold;

  SaleItemTemp({
    required this.stock,
    required this.nameTrade, // زیادکرا
    required this.unitType,
    required this.qty,
    required this.priceSold,
  });

  double get total => priceSold * qty;
}
