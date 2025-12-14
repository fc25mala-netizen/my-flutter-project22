import 'package:flutter/material.dart';
import '../../../core/models/data_models.dart';
import '../services/transfer_service.dart';
import '../../inventory/services/medicine_service.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen>
    with SingleTickerProviderStateMixin {
  final _transferService = TransferService();
  final _medicineService = MedicineService();
  late TabController _tabController;

  List<Map<String, dynamic>> _branches = [];
  int? _selectedBranchId;
  final _noteController = TextEditingController();

  List<Medicine> _allMedicines = [];
  Medicine? _selectedMedicine;
  final _qtyController = TextEditingController();
  final List<TransferItemTemp> _cart = [];

  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final branches = await _transferService.getOtherBranches();
    final medicines = await _medicineService.getAllMedicines();
    final history = await _transferService.getTransferHistory();

    if (mounted) {
      setState(() {
        _branches = branches;
        _allMedicines = medicines;
        _history = history;
        _isLoading = false;
      });
    }
  }

  void _addToCart() {
    if (_selectedMedicine == null || _qtyController.text.isEmpty) return;

    setState(() {
      _cart.add(TransferItemTemp(
        medicine: _selectedMedicine!,
        stockId: 1, // Dummy data
        qty: int.parse(_qtyController.text),
        costPrice: 1000.0, // Dummy data
      ));
      _selectedMedicine = null;
      _qtyController.clear();
    });
  }

  Future<void> _submitTransfer() async {
    final currentContext = context;
    if (_selectedBranchId == null || _cart.isEmpty) {
      if (currentContext.mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(content: Text("تکایە لق و دەرمان هەڵبژێرە")));
      }
      return;
    }

    try {
      await _transferService.createTransfer(
        toBranchId: _selectedBranchId!,
        items: _cart,
        note: _noteController.text,
      );

      if (currentContext.mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(const SnackBar(
            content: Text("بە سەرکەوتوویی نێردرا"),
            backgroundColor: Colors.green));
        setState(() {
          _cart.clear();
          _noteController.clear();
          _selectedBranchId = null;
        });
        _loadData();
      }
    } catch (e) {
      if (currentContext.mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
            SnackBar(content: Text("هەڵە: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        toolbarHeight: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF10B981),
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.send), text: "ناردنی نوێ"),
            Tab(icon: Icon(Icons.history), text: "مێژووی گواستنەوە"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildNewTransferTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildNewTransferTab() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text("زانیاری ناردن",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedBranchId,
                    decoration: const InputDecoration(labelText: "بۆ لقی..."),
                    items: _branches
                        .map((b) => DropdownMenuItem<int>(
                            value: b['id'], child: Text(b['name'])))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedBranchId = val),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(labelText: "تێبینی")),
                  const Divider(height: 40),
                  DropdownButtonFormField<Medicine>(
                    initialValue: _selectedMedicine,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: "دەرمان هەڵبژێرە"),
                    items: _allMedicines
                        .map((m) => DropdownMenuItem(
                            value: m, child: Text(m.nameTrade)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedMedicine = val),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: "ژمارە (دانە)")),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _addToCart,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text("زیادکردن بۆ لیست"),
                  )
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Expanded(
                child: Card(
                  margin: const EdgeInsets.all(16),
                  child: ListView.separated(
                    itemCount: _cart.length,
                    separatorBuilder: (c, i) => const Divider(),
                    itemBuilder: (ctx, i) {
                      final item = _cart[i];
                      return ListTile(
                        title: Text(item.medicine.nameTrade,
                            style: const TextStyle(color: Colors.white)),
                        trailing: Text("${item.qty} دانە",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                        leading: IconButton(
                          icon: const Icon(Icons.remove_circle,
                              color: Colors.red),
                          onPressed: () => setState(() => _cart.removeAt(i)),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitTransfer,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.black),
                    child: const Text("ناردنی کاڵاکان",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildHistoryTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _history.length,
      itemBuilder: (ctx, i) {
        final tr = _history[i];
        bool isPending = tr['status'] == 'PENDING';
        return Card(
          color: const Color(0xFF16181D),
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isPending ? Colors.orange : Colors.green,
              child: Icon(isPending ? Icons.hourglass_empty : Icons.check,
                  color: Colors.white),
            ),
            title: Text("گواستنەوە # ${tr['id']}",
                style: const TextStyle(color: Colors.white)),
            subtitle:
                Text("بەروار: ${tr['date_time'].toString().substring(0, 16)}"),
            trailing: Chip(
              label: Text(tr['status']),
              backgroundColor: isPending
                  ? Colors.orange.withAlpha(51)
                  : Colors.green.withAlpha(51),
              labelStyle:
                  TextStyle(color: isPending ? Colors.orange : Colors.green),
            ),
          ),
        );
      },
    );
  }
}
