import 'package:flutter/material.dart';
import '../../../core/models/data_models.dart';
import '../services/finance_service.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen>
    with SingleTickerProviderStateMixin {
  final _service = FinanceService();
  late TabController _tabController;

  // Data Variables
  Map<String, double> _summary = {};
  List<Map<String, dynamic>> _expenses = [];
  List<Supplier> _debtSuppliers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final summary = await _service.getDailySummary();
      final expenses = await _service.getRecentExpenses();
      final debts = await _service.getSuppliersWithDebt();

      if (mounted) {
        setState(() {
          _summary = summary;
          _expenses = expenses;
          _debtSuppliers = debts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        debugPrint("Error loading finance data: $e");
      }
    }
  }

  void _showAddExpenseDialog() {
    final catController = TextEditingController();
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16181D),
        title: const Text("زیادکردنی خەرجی نوێ",
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: catController,
                decoration: const InputDecoration(
                    labelText: "جۆر (مەسەلەن: کرێ، نانخواردن)")),
            const SizedBox(height: 10),
            TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "بڕی پارە")),
            const SizedBox(height: 10),
            TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: "تێبینی")),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("پەشیمانم")),
          ElevatedButton(
            onPressed: () async {
              if (amountController.text.isNotEmpty &&
                  catController.text.isNotEmpty) {
                final currentContext = ctx;
                await _service.addExpense(catController.text,
                    double.parse(amountController.text), noteController.text);
                if (currentContext.mounted) Navigator.pop(currentContext);
                _loadData();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("خەرجکردن"),
          )
        ],
      ),
    );
  }

  void _showPayDebtDialog(Supplier supplier) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16181D),
        title: Text("دانەوەی قەرز: ${supplier.name}",
            style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("کۆی قەرز: ${supplier.balanceIQD} IQD",
                style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 15),
            TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "بڕی پارەی دانەوە")),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              if (amountController.text.isNotEmpty) {
                final currentContext = ctx;
                await _service.paySupplierDebt(
                    supplier.id!, double.parse(amountController.text));
                if (currentContext.mounted) Navigator.pop(currentContext);
                _loadData();
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.black),
            child: const Text("دانەوە"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF10B981),
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: "پوختەی ڕۆژ"),
            Tab(icon: Icon(Icons.money_off), text: "خەرجییەکان"),
            Tab(icon: Icon(Icons.account_balance), text: "قەرزی مەندوب"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDashboardTab(),
                _buildExpensesTab(),
                _buildDebtsTab(),
              ],
            ),
    );
  }

  Widget _buildDashboardTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const Text("دۆخی دارایی ئەمڕۆ",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 30),
          Row(
            children: [
              _summaryCard("کۆی فرۆشتن", _summary['sales'] ?? 0, Colors.blue,
                  Icons.point_of_sale),
              const SizedBox(width: 20),
              _summaryCard("خەرجییەکان", _summary['expenses'] ?? 0,
                  Colors.redAccent, Icons.money_off),
              const SizedBox(width: 20),
              _summaryCard("کڕین (کاش)", _summary['purchases'] ?? 0,
                  Colors.orange, Icons.shopping_cart),
            ],
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(30),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                const Color(0xFF10B981).withAlpha(51),
                Colors.transparent
              ]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF10B981).withAlpha(77)),
            ),
            child: Column(
              children: [
                const Text("پارەی ناو دەخلە (Net Cash)",
                    style: TextStyle(fontSize: 18, color: Colors.grey)),
                const SizedBox(height: 10),
                Text(
                  "${(_summary['net_cash'] ?? 0).toStringAsFixed(0)} IQD",
                  style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                      shadows: [
                        BoxShadow(color: Color(0xFF10B981), blurRadius: 20)
                      ]),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildExpensesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: _showAddExpenseDialog,
              icon: const Icon(Icons.add),
              label: const Text("زیادکردنی خەرجی"),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _expenses.length,
            itemBuilder: (ctx, i) {
              final exp = _expenses[i];
              return Card(
                color: const Color(0xFF16181D),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Colors.redAccent,
                      child: Icon(Icons.money_off, color: Colors.white)),
                  title: Text(exp['category'],
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(exp['note'] ?? '',
                      style: const TextStyle(color: Colors.grey)),
                  trailing: Text(
                    "-${exp['amount']} IQD",
                    style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDebtsTab() {
    return _debtSuppliers.isEmpty
        ? const Center(
            child: Text("سوپاس بۆ خوا، قەرزاری هیچ مەندوبێک نیت!",
                style: TextStyle(color: Colors.grey)))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _debtSuppliers.length,
            itemBuilder: (ctx, i) {
              final supplier = _debtSuppliers[i];
              return Card(
                color: const Color(0xFF16181D),
                child: ListTile(
                  leading: const Icon(Icons.business, color: Colors.orange),
                  title: Text(supplier.name,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(supplier.phone ?? "No Phone"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("${supplier.balanceIQD} IQD",
                          style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      const SizedBox(width: 15),
                      ElevatedButton(
                        onPressed: () => _showPayDebtDialog(supplier),
                        child: const Text("دانەوە"),
                      )
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _summaryCard(String title, double value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF16181D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(77)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              "${value.toStringAsFixed(0)} IQD",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
