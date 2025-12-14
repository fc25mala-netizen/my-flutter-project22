import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/pos_provider.dart';
import '../widgets/pos_widgets.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // کاتێک شاشەکە دەکرێتەوە، دەرمانەکان بار دەکەین
    // بەکارهێنانی addPostFrameCallback بۆ ئەوەی دڵنیابین شاشەکە دروست بووە
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PosProvider>(context, listen: false).loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    // بەکارهێنانی Provider بۆ گوێگرتن لە گۆڕانکارییەکان
    final provider = Provider.of<PosProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent, // باکگراوند لە MainLayout وەردەگرێت
      body: Row(
        children: [
          // ===============================================
          // بەشی چەپ: وەسڵ و سەبەتە (Cart Panel)
          // ===============================================
          Container(
            width: 400, // پانی دیاریکراو بۆ وەسڵ
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16181D)
                  .withAlpha(230), // Glass effect background
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withAlpha(13)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(51),
                  blurRadius: 20,
                  offset: const Offset(5, 5),
                )
              ],
            ),
            child: Column(
              children: [
                // 1. سەرناوی وەسڵ
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt_long, color: Color(0xFF10B981)),
                          SizedBox(width: 10),
                          Text("وەسڵی نوێ",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ],
                      ),
                      IconButton(
                        onPressed: () => provider.clearCart(),
                        tooltip: "پاککردنەوەی هەمووی",
                        icon: const Icon(Icons.delete_sweep,
                            color: Colors.redAccent),
                      )
                    ],
                  ),
                ),

                // 2. لیستی سەبەتە (Items List)
                Expanded(
                  child: provider.cart.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shopping_basket_outlined,
                                  size: 60, color: Colors.grey.withAlpha(77)),
                              const SizedBox(height: 10),
                              Text("سەبەتە بەتاڵە",
                                  style: TextStyle(
                                      color: Colors.grey.withAlpha(128))),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: provider.cart.length,
                          itemBuilder: (context, index) {
                            return CartItemWidget(
                              item: provider.cart[index],
                              index: index,
                            );
                          },
                        ),
                ),

                // 3. بەشی خوارەوە (کۆ و پارەدان)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF121418), // تۆزێک تاریکتر
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(20)),
                    border: Border(top: BorderSide(color: Colors.white10)),
                  ),
                  child: Column(
                    children: [
                      // زانیاری پارە
                      _buildSummaryRow("کۆی گشتی",
                          "${provider.totalAmount.toStringAsFixed(0)} IQD"),
                      const SizedBox(height: 8),
                      // خانەی داشکاندن
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("داشکاندن",
                              style: TextStyle(color: Colors.grey)),
                          SizedBox(
                            width: 100,
                            height: 35,
                            child: TextField(
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 0),
                                isDense: true,
                                hintText: "0",
                              ),
                              onChanged: (val) {
                                provider.setDiscount(double.tryParse(val) ?? 0);
                              },
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("سافی وەسڵ",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          Text(
                            "${provider.finalAmount.toStringAsFixed(0)} IQD",
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                                shadows: [
                                  BoxShadow(
                                      color: Color(0xFF10B981), blurRadius: 10)
                                ]),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // دوگمەی تەواوکردن
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: provider.isLoading || provider.cart.isEmpty
                              ? null
                              : () async {
                                  bool success = await provider.checkout();
                                  if (success && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                "فرۆشتنەکە بە سەرکەوتوویی تۆمارکرا"),
                                            backgroundColor: Colors.green));
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.black,
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: provider.isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.black)
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.print),
                                    SizedBox(width: 10),
                                    Text("وەەرگرتنی پارە و چاپکردن",
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ===============================================
          // بەشی ڕاست: گرید (تۆڕی) دەرمانەکان
          // ===============================================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // 1. گەڕان و فیلتەر
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => provider.search(val),
                          decoration: InputDecoration(
                            hintText: "گەڕان بەپێی ناو یان بارکۆد (F2)...",
                            prefixIcon:
                                const Icon(Icons.search, color: Colors.grey),
                            fillColor: const Color(0xFF1A1D24),
                            filled: true,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                            color: const Color(0xFF1A1D24),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Row(
                          children: [
                            Icon(Icons.filter_list, color: Colors.grey),
                            SizedBox(width: 8),
                            Text("گشتی", style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 2. تۆڕی دەرمانەکان (Grid)
                  Expanded(
                    child: provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : provider.products.isEmpty
                            ? const Center(child: Text("هیچ دەرمانێک نییە"))
                            : GridView.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 200, // پانی کارتەکان
                                  childAspectRatio: 0.85, // ڕێژەی بەرزی
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: provider.products.length,
                                itemBuilder: (context, index) {
                                  final product = provider.products[index];
                                  return ProductGridItem(
                                    product: product,
                                    onTap: () {
                                      // زیادکردن بۆ سەبەتە
                                      // لێرە دەتوانین دیالۆگ بکەینەوە بۆ هەڵبژاردنی (پاکەت/شریت)
                                      // بەڵام بۆ خێرایی ئێستا ڕاستەوخۆ پاکەت زیاد دەکەین
                                      // ئەگەر ویستت دەتوانین بیگۆڕین
                                      provider.addToCart(product,
                                          unitType: 'Packet');
                                    },
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
