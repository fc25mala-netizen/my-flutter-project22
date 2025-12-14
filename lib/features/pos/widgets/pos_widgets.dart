import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/pos_provider.dart';
import '../services/pos_service.dart'; // بۆ دەستگەیشتن بە SaleItemTemp

// ==========================================
// 1. کارتی دەرمان (Product Card) - بۆ لای ڕاست
// ==========================================
class ProductGridItem extends StatelessWidget {
  final ProductDisplay product;
  final VoidCallback onTap;

  const ProductGridItem({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ڕەنگی کارتەکە بەپێی ئەوەی ماوە یان نا
    final bool isLowStock = product.stock.quantity < 10;
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      shadowColor: theme.primaryColor.withAlpha(51),
      color: const Color(0xFF16181D), // Dark Card Color
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isLowStock
              ? Colors.red.withAlpha(128)
              : Colors.white.withAlpha(13),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: theme.primaryColor.withAlpha(26),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // بەشی سەرەوە: ئایکۆن و ژمارەی ماوە
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1D24),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.medication,
                      color: isLowStock ? Colors.red : theme.primaryColor,
                      size: 20,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isLowStock
                          ? Colors.red.withAlpha(51)
                          : Colors.grey.withAlpha(51),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "${product.stock.quantity} ماوە",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isLowStock ? Colors.red : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ناوی دەرمان
              Expanded(
                child: Text(
                  product.nameTrade,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              Text(
                product.barcode,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),

              const SizedBox(height: 8),

              // نرخ و دوگمەی زیادکردن
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${product.stock.sellPricePack.toStringAsFixed(0)} IQD",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                            shadows: [
                              Shadow(
                                  color: theme.primaryColor.withAlpha(128),
                                  blurRadius: 10)
                            ]),
                      ),
                      Text(
                        "پاکەت",
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFF2D303E),
                    child: Icon(Icons.add, size: 16, color: Colors.white),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. ڕیزی ناو سەبەتە (Cart Item) - بۆ لای چەپ
// ==========================================
class CartItemWidget extends StatelessWidget {
  final SaleItemTemp item;
  final int index;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PosProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(13)),
      ),
      child: Row(
        children: [
          // زانیاری ناو
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nameTrade, // Now we have the name!
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withAlpha(77),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.unitType == 'Packet' ? "پاکەت" : "شریت",
                        style: const TextStyle(
                            fontSize: 10, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${item.priceSold.toStringAsFixed(0)} IQD",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                )
              ],
            ),
          ),

          // کۆنتڕۆڵی ژمارە (+ / -)
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F1115),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.withAlpha(51)),
            ),
            child: Row(
              children: [
                _iconBtn(Icons.remove, () => provider.decreaseQty(index)),
                SizedBox(
                  width: 30,
                  child: Text(
                    "${item.qty}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                _iconBtn(Icons.add, () => provider.increaseQty(index)),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // نرخی کۆ
          SizedBox(
            width: 70,
            child: Text(
              item.total.toStringAsFixed(0),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),

          // دوگمەی سڕینەوە
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 20, color: Colors.redAccent),
            onPressed: () => provider.removeFromCart(index),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }
}
