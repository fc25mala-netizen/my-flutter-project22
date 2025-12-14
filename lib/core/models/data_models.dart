// ئەم فایلە هەموو شێوەکانی داتا (Classes) لەخۆ دەگرێت
// بۆ ئەوەی داتا لە داتابەیسەوە وەربگرین و بیگۆڕین بۆ Dart Object

// 1. بەکارهێنەر (User)
class User {
  final int? id;
  final String username;
  final String fullName;
  final String role; // 'admin', 'user'
  final bool canDiscount;
  final bool canSeeCost;
  final bool canDeleteInvoice;
  final bool canSellBelowCost;

  User({
    this.id,
    required this.username,
    required this.fullName,
    this.role = 'user',
    this.canDiscount = false,
    this.canSeeCost = false,
    this.canDeleteInvoice = false,
    this.canSellBelowCost = false,
  });

  // گۆڕین بۆ Map (بۆ ناردن بۆ داتابەیس)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'role': role,
      'can_discount': canDiscount ? 1 : 0,
      'can_see_cost': canSeeCost ? 1 : 0,
      'can_delete_invoice': canDeleteInvoice ? 1 : 0,
      'can_sell_below_cost': canSellBelowCost ? 1 : 0,
    };
  }

  // وەرگرتن لە داتابەیسەوە
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      fullName: map['full_name'] ?? '',
      role: map['role'] ?? 'user',
      canDiscount: map['can_discount'] == 1,
      canSeeCost: map['can_see_cost'] == 1,
      canDeleteInvoice: map['can_delete_invoice'] == 1,
      canSellBelowCost: map['can_sell_below_cost'] == 1,
    );
  }
}

// 2. جۆر (Category)
class Category {
  final int? id;
  final String name;

  Category({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name']);
  }
}

// 3. دەرمان (Medicine) - پێناسە
class Medicine {
  final int? id;
  final String primaryBarcode;
  final String nameTrade;
  final String? nameScientific;
  final int? categoryId;
  final String? imagePath;
  final int packSize; // هەر پاکەتێک چەند شریتی تێدایە؟
  final int minStockAlert;

  Medicine({
    this.id,
    required this.primaryBarcode,
    required this.nameTrade,
    this.nameScientific,
    this.categoryId,
    this.imagePath,
    this.packSize = 1,
    this.minStockAlert = 10,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'primary_barcode': primaryBarcode,
      'name_trade': nameTrade,
      'name_scientific': nameScientific,
      'category_id': categoryId,
      'image_path': imagePath,
      'pack_size': packSize,
      'min_stock_alert': minStockAlert,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      primaryBarcode: map['primary_barcode'],
      nameTrade: map['name_trade'],
      nameScientific: map['name_scientific'],
      categoryId: map['category_id'],
      imagePath: map['image_path'],
      packSize: map['pack_size'] ?? 1,
      minStockAlert: map['min_stock_alert'] ?? 10,
    );
  }
}

// 4. کۆگا (Stock) - بەروار و نرخ
class Stock {
  final int? id;
  final int medicineId;
  final String expiryDate;
  final String? batchNumber;
  final int quantity; // ژمارە بە بچوکترین یەکە (شریت/دانە)
  final double costPricePack;
  final double sellPricePack;
  final double? sellPricePart; // نرخی شریت

  Stock({
    this.id,
    required this.medicineId,
    required this.expiryDate,
    this.batchNumber,
    this.quantity = 0,
    required this.costPricePack,
    required this.sellPricePack,
    this.sellPricePart,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'expiry_date': expiryDate,
      'batch_number': batchNumber,
      'total_quantity_smallest_unit': quantity,
      'cost_price_pack': costPricePack,
      'sell_price_pack': sellPricePack,
      'sell_price_part': sellPricePart,
    };
  }

  factory Stock.fromMap(Map<String, dynamic> map) {
    return Stock(
      id: map['id'],
      medicineId: map['medicine_id'],
      expiryDate: map['expiry_date'],
      batchNumber: map['batch_number'],
      quantity: map['total_quantity_smallest_unit'] ?? 0,
      costPricePack: map['cost_price_pack'],
      sellPricePack: map['sell_price_pack'],
      sellPricePart: map['sell_price_part'],
    );
  }
}

// 5. مەندوب (Supplier)
class Supplier {
  final int? id;
  final String name;
  final String? phone;
  final double balanceIQD;
  final double balanceUSD;

  Supplier({
    this.id,
    required this.name,
    this.phone,
    this.balanceIQD = 0.0,
    this.balanceUSD = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'balance_iqd': balanceIQD,
      'balance_usd': balanceUSD,
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      balanceIQD: map['balance_iqd'] ?? 0.0,
      balanceUSD: map['balance_usd'] ?? 0.0,
    );
  }
}

// 6. کڕیار (Customer)
class Customer {
  final int? id;
  final String name;
  final String? phone;
  final double totalDebt;

  Customer({this.id, required this.name, this.phone, this.totalDebt = 0.0});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'total_debt': totalDebt,
      };

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      totalDebt: map['total_debt'] ?? 0.0,
    );
  }
}
