import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

// --- Import Screens ---
// دڵنیابەرەوە ئەم فایلانە هەموویان لە شوێنی خۆیاندان
import '../features/pos/screens/pos_screen.dart';
import '../features/inventory/screens/inventory_screen.dart';
import '../features/purchase/screens/purchase_screen.dart';
import '../features/reports/screens/finance_screen.dart';
import '../features/transfers/screens/transfer_screen.dart';
import '../features/settings/screens/settings_screen.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    // وەرگرتنی ژمارەی پەڕەی ئێستا
    final appProvider = Provider.of<AppProvider>(context);
    final int selectedIndex = appProvider.currentIndex;

    return Scaffold(
      body: Row(
        children: [
          // ------------------------------------------------
          // Sidebar
          // ------------------------------------------------
          Container(
            width: 260,
            color: const Color(0xFF16181D),
            child: Column(
              children: [
                // Logo
                Container(
                  height: 100,
                  alignment: Alignment.center,
                  // چاککردنی هەڵەی decoration:
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withAlpha(102),
                                blurRadius: 10,
                              )
                            ]),
                        child: const Icon(Icons.local_pharmacy,
                            color: Colors.black),
                      ),
                      const SizedBox(width: 12),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'NotoSansArabic'),
                          children: [
                            TextSpan(
                                text: "Sina ",
                                style: TextStyle(color: Colors.white)),
                            TextSpan(
                                text: "Soft",
                                style: TextStyle(
                                    color: Color(
                                        0xFF10B981))), // ڕەنگەکە ڕاستەوخۆ دیاری کراوە بۆ دڵنیایی
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Menu Items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    children: [
                      _buildMenuItem(context, 0, "کاشێر (POS)",
                          Icons.point_of_sale, selectedIndex),
                      _buildMenuItem(
                          context, 1, "کۆگا", Icons.inventory_2, selectedIndex),
                      _buildMenuItem(context, 2, "کڕین", Icons.shopping_cart,
                          selectedIndex),
                      _buildMenuItem(context, 3, "ژمێریاری",
                          Icons.account_balance_wallet, selectedIndex),
                      _buildMenuItem(context, 4, "گواستنەوە", Icons.swap_horiz,
                          selectedIndex),
                    ],
                  ),
                ),

                // Settings
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: _buildMenuItem(
                      context, 5, "ڕێکخستنەکان", Icons.settings, selectedIndex),
                ),
              ],
            ),
          ),

          // ------------------------------------------------
          // Content
          // ------------------------------------------------
          Expanded(
            child: Column(
              children: [
                // Header
                Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F1115),
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        appProvider.currentTitle,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      const CircleAvatar(
                        backgroundColor: Color(0xFF16181D),
                        child: Icon(Icons.person, color: Colors.white),
                      )
                    ],
                  ),
                ),

                // IndexedStack بۆ گۆڕینی پەڕەکان
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: const [
                      PosScreen(), // 0
                      InventoryScreen(), // 1
                      PurchaseScreen(), // 2
                      FinanceScreen(), // 3
                      TransferScreen(), // 4
                      SettingsScreen(), // 5
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, int index, String title,
      IconData icon, int selectedIndex) {
    final bool isSelected = index == selectedIndex;
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => appProvider.changePage(index),
          borderRadius: BorderRadius.circular(10),
          hoverColor: Colors.white.withAlpha(13),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isSelected
                  ? const Color(0xFF10B981).withAlpha(26)
                  : Colors.transparent,
              border: isSelected
                  ? Border.all(color: const Color(0xFF10B981).withAlpha(128))
                  : Border.all(color: Colors.transparent),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? const Color(0xFF10B981) : Colors.grey,
                  size: 22,
                ),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
