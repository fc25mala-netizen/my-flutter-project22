import 'package:flutter/material.dart';
import '../../../core/models/data_models.dart';
import '../services/pos_service.dart';

// This class is for displaying products in the POS screen (Stock + Name)
class ProductDisplay {
  final Stock stock;
  final String nameTrade;
  final String barcode;
  final int packSize;

  ProductDisplay({
    required this.stock,
    required this.nameTrade,
    required this.barcode,
    required this.packSize,
  });
}

class PosProvider extends ChangeNotifier {
  final PosService _service = PosService();

  // Lists
  List<ProductDisplay> _allProducts = []; // All products
  List<ProductDisplay> _filteredProducts = []; // Those that appear in search
  final List<SaleItemTemp> _cart = []; // Shopping cart

  bool _isLoading = false;

  // Getters
  List<ProductDisplay> get products => _filteredProducts;
  List<SaleItemTemp> get cart => _cart;
  bool get isLoading => _isLoading;

  // Calculations
  double get totalAmount => _cart.fold(0, (sum, item) => sum + item.total);
  double discount = 0;
  double get finalAmount => totalAmount - discount;

  // 1. Load products from stock
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final dbHelper = _service.dbHelper;
      final db = await dbHelper.database;

      final result = await db.rawQuery('''
        SELECT Stocks.*, 
               Medicines.name_trade, 
               Medicines.primary_barcode, 
               Medicines.pack_size
        FROM Stocks
        INNER JOIN Medicines ON Stocks.medicine_id = Medicines.id
        WHERE Stocks.total_quantity_smallest_unit > 0
        ORDER BY Medicines.name_trade ASC
      ''');

      _allProducts = result.map((row) {
        return ProductDisplay(
          stock: Stock.fromMap(row),
          nameTrade: row['name_trade'] as String,
          barcode: row['primary_barcode'] as String,
          packSize: row['pack_size'] as int,
        );
      }).toList();

      _filteredProducts = _allProducts;
    } catch (e) {
      // Instead of print, use debugPrint for better debugging
      debugPrint("Error loading POS products: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Search
  void search(String query) {
    if (query.isEmpty) {
      _filteredProducts = _allProducts;
    } else {
      _filteredProducts = _allProducts.where((p) {
        return p.nameTrade.toLowerCase().contains(query.toLowerCase()) ||
            p.barcode.startsWith(query);
      }).toList();
    }
    notifyListeners();
  }

  // 3. Add to Cart
  void addToCart(ProductDisplay product, {String unitType = 'Packet'}) {
    final index = _cart.indexWhere((item) =>
        item.stock.id == product.stock.id && item.unitType == unitType);

    if (index != -1) {
      _cart[index].qty++;
    } else {
      double price = unitType == 'Packet'
          ? product.stock.sellPricePack
          : (product.stock.sellPricePart ??
              (product.stock.sellPricePack / product.packSize));

      _cart.add(SaleItemTemp(
        stock: product.stock,
        nameTrade: product.nameTrade, // Fix: Pass the trade name
        unitType: unitType,
        qty: 1,
        priceSold: price,
      ));
    }
    notifyListeners();
  }

  // 4. Increase quantity in cart
  void increaseQty(int index) {
    // Optional: Check if stock is available before increasing
    _cart[index].qty++;
    notifyListeners();
  }

  // 5. Decrease quantity or remove
  void decreaseQty(int index) {
    if (_cart[index].qty > 1) {
      _cart[index].qty--;
    } else {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  // 6. Remove item from cart
  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  // 7. Clear entire cart
  void clearCart() {
    _cart.clear();
    discount = 0;
    notifyListeners();
  }

  // 8. Set discount
  void setDiscount(double value) {
    discount = value;
    notifyListeners();
  }

  // 9. Checkout
  Future<bool> checkout() async {
    if (_cart.isEmpty) return false;

    _isLoading = true;
    notifyListeners();

    try {
      await _service.saveSale(
        totalAmount: totalAmount,
        discount: discount,
        items: _cart,
      );

      clearCart();
      await loadProducts();

      return true;
    } catch (e) {
      debugPrint("Checkout Error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
