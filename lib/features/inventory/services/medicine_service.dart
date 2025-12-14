import '../../../core/database/database_helper.dart';
import '../../../core/models/data_models.dart';

class MedicineService {
  final dbHelper = DatabaseHelper.instance;

  // 1. هێنانی هەموو دەرمانەکان
  Future<List<Medicine>> getAllMedicines() async {
    final db = await dbHelper.database;
    // تێبینی: `is_deleted = 0` بۆ ئەوەیە ئەوانەی سڕاونەتەوە نیشان نەدات (Soft Delete)
    final result = await db.query(
      'Medicines',
      where: 'is_deleted = 0',
      orderBy: 'id DESC', // تازەترین دەرمان لە سەرەوە
    );
    return result.map((json) => Medicine.fromMap(json)).toList();
  }

  // 2. زیادکردنی دەرمانی نوێ
  Future<int> addMedicine(Medicine medicine) async {
    final db = await dbHelper.database;
    return await db.insert('Medicines', medicine.toMap());
  }

  // 3. سڕینەوەی دەرمان (Soft Delete)
  Future<int> deleteMedicine(int id) async {
    final db = await dbHelper.database;
    // ناسڕینەوە، تەنها دەیخەینە سەلەی خۆڵ
    return await db.update(
      'Medicines',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 4. هێنانی جۆرەکان (Categories) بۆ لیست
  Future<List<Category>> getCategories() async {
    final db = await dbHelper.database;
    final result = await db.query('Categories');
    return result.map((json) => Category.fromMap(json)).toList();
  }

  // 5. زیادکردنی جۆری نوێ (ئەگەر لە لیستەکە نەبوو)
  Future<int> addCategory(String name) async {
    final db = await dbHelper.database;
    return await db.insert('Categories', {'name': name});
  }
}
