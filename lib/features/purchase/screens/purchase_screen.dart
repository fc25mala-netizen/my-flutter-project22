import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/data_models.dart';
import '../services/purchase_service.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _service = PurchaseService();

  List<Supplier> _suppliers = [];
  int? _selectedSupplierId;
  final _invoiceRefController = TextEditingController();

  Medicine? _selectedMedicine;
  final _searchController = TextEditingController();
  final _expiryController = TextEditingController();
  final _qtyController = TextEditingController();
  final _bonusController = TextEditingController(text: "0");
  final _costController = TextEditingController();
  final _sellController = TextEditingController();
  String _selectedUnit = 'Packet';

  final List<PurchaseItemTemp> _cartItems = [];

  final _discountController = TextEditingController(text: "0");
  final _paidController = TextEditingController(text: "0");

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
    _invoiceRefController.text =
        DateFormat('yyyyMMdd-HHmm').format(DateTime.now());
  }

  Future<void> _loadSuppliers() async {
    final list = await _service.getSuppliers();
    if (mounted) {
      setState(() => _suppliers = list);
    }
  }

  void _addToCart() {
    final currentContext = context;
    if (_selectedMedicine == null ||
        _qtyController.text.isEmpty ||
        _costController.text.isEmpty ||
        _expiryController.text.isEmpty) {
      if (currentContext.mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(content: Text("تکایە هەموو خانەکان پڕ بکەرەوە")));
      }
      return;
    }

    setState(() {
      _cartItems.add(PurchaseItemTemp(
        medicine: _selectedMedicine!,
        expiryDate: _expiryController.text,
        unitType: _selectedUnit,
        qtyEntered: int.parse(_qtyController.text),
        bonus: int.tryParse(_bonusController.text) ?? 0,
        costPrice: double.parse(_costController.text),
        sellPrice: double.tryParse(_sellController.text) ?? 0,
        packSizeOfMedicine: _selectedMedicine!.packSize,
      ));

      _selectedMedicine = null;
      _searchController.clear();
      _qtyController.clear();
      _costController.clear();
      _sellController.clear();
      _bonusController.text = "0";
    });
  }

  Future<void> _saveInvoice() async {
    final currentContext = context;
    if (_selectedSupplierId == null || _cartItems.isEmpty) return;

    try {
      double total = _cartItems.fold(0, (sum, item) => sum + item.totalRow);

      await _service.saveInvoice(
        supplierId: _selectedSupplierId!,
        refNumber: _invoiceRefController.text,
        totalAmount: total,
        discount: double.tryParse(_discountController.text) ?? 0,
        paidAmount: double.tryParse(_paidController.text) ?? 0,
        items: _cartItems,
      );
      if (currentContext.mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(const SnackBar(
            content: Text("وەسڵەکە بە سەرکەوتوویی تۆمارکرا"),
            backgroundColor: Colors.green));

        setState(() {
          _cartItems.clear();
          _invoiceRefController.text =
              DateFormat('yyyyMMdd-HHmm').format(DateTime.now());
        });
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
    double totalBill = _cartItems.fold(0, (sum, item) => sum + item.totalRow);
    double netTotal =
        totalBill - (double.tryParse(_discountController.text) ?? 0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView(
                  children: [
                    const Text("تۆمارکردنی وەسڵی کڕین",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _selectedSupplierId,
                            decoration: const InputDecoration(
                                labelText: "مەندوب",
                                prefixIcon: Icon(Icons.person)),
                            dropdownColor: const Color(0xFF1A1D24),
                            items: _suppliers
                                .map((s) => DropdownMenuItem(
                                    value: s.id, child: Text(s.name)))
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedSupplierId = val),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _invoiceRefController,
                            decoration: const InputDecoration(
                                labelText: "ژمارەی وەسڵ",
                                prefixIcon: Icon(Icons.receipt)),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 40),
                    InkWell(
                      onTap: () async {
                        final currentContext = context;
                        final medList = await _service.searchMedicines("");
                        if (currentContext.mounted) {
                          showDialog(
                              context: currentContext,
                              builder: (c) => AlertDialog(
                                    content: SizedBox(
                                        width: 300,
                                        height: 300,
                                        child: ListView.builder(
                                          itemCount: medList.length,
                                          itemBuilder: (c, i) => ListTile(
                                            title: Text(medList[i].nameTrade),
                                            onTap: () {
                                              setState(() {
                                                _selectedMedicine = medList[i];
                                                _searchController.text =
                                                    medList[i].nameTrade;
                                              });
                                              Navigator.pop(c);
                                            },
                                          ),
                                        )),
                                  ));
                        }
                      },
                      child: IgnorePointer(
                        child: TextFormField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                              labelText: "کلیک بکە بۆ هەڵبژاردنی دەرمان",
                              prefixIcon: Icon(Icons.medication)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: TextFormField(
                                controller: _expiryController,
                                decoration: const InputDecoration(
                                    labelText: "بەروار (YYYY-MM-DD)",
                                    hintText: "2026-01-01"))),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedUnit,
                            decoration: const InputDecoration(labelText: "جۆر"),
                            dropdownColor: const Color(0xFF1A1D24),
                            items: const [
                              DropdownMenuItem(
                                  value: 'Packet', child: Text("پاکەت")),
                              DropdownMenuItem(
                                  value: 'Strip', child: Text("شریت")),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedUnit = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: TextFormField(
                                controller: _qtyController,
                                decoration:
                                    const InputDecoration(labelText: "ژمارە"))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: TextFormField(
                                controller: _bonusController,
                                decoration:
                                    const InputDecoration(labelText: "بۆنەس"))),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: TextFormField(
                                controller: _costController,
                                decoration: const InputDecoration(
                                    labelText: "نرخی کڕین",
                                    prefixIcon: Icon(Icons.attach_money)))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: TextFormField(
                                controller: _sellController,
                                decoration: const InputDecoration(
                                    labelText: "نرخی فرۆشتن",
                                    prefixIcon: Icon(Icons.sell)))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _addToCart,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text("زیادکردن بۆ لیست"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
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
                    margin:
                        const EdgeInsets.only(top: 16, bottom: 16, left: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1A1D24),
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          child: const Row(
                            children: [
                              Expanded(
                                  flex: 3,
                                  child: Text("دەرمان",
                                      style: TextStyle(color: Colors.grey))),
                              Expanded(
                                  child: Text("جۆر",
                                      style: TextStyle(color: Colors.grey))),
                              Expanded(
                                  child: Text("ژمارە",
                                      style: TextStyle(color: Colors.grey))),
                              Expanded(
                                  child: Text("نرخ",
                                      style: TextStyle(color: Colors.grey))),
                              Expanded(
                                  child: Text("کۆ",
                                      style: TextStyle(color: Colors.grey))),
                              SizedBox(width: 40),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _cartItems.length,
                            separatorBuilder: (c, i) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = _cartItems[index];
                              return Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                        flex: 3,
                                        child: Text(item.medicine.nameTrade,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold))),
                                    Expanded(
                                        child: Chip(
                                            label: Text(item.unitType,
                                                style: const TextStyle(
                                                    fontSize: 10)),
                                            padding: EdgeInsets.zero)),
                                    Expanded(
                                        child: Text(
                                            "${item.qtyEntered} + ${item.bonus}")),
                                    Expanded(
                                        child: Text(
                                            item.costPrice.toStringAsFixed(0))),
                                    Expanded(
                                        child: Text(
                                            item.totalRow.toStringAsFixed(0),
                                            style: const TextStyle(
                                                color: Color(0xFF10B981)))),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red, size: 20),
                                      onPressed: () => setState(
                                          () => _cartItems.removeAt(index)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF16181D),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("کۆی گشتی:",
                              style: TextStyle(color: Colors.grey)),
                          Text(totalBill.toStringAsFixed(0),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                              child: TextField(
                                  controller: _discountController,
                                  onChanged: (v) => setState(() {}),
                                  decoration: const InputDecoration(
                                      labelText: "داشکاندن"))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: TextField(
                                  controller: _paidController,
                                  onChanged: (v) => setState(() {}),
                                  decoration: const InputDecoration(
                                      labelText: "پارەی دراو"))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("سافی وەسڵ:",
                              style: TextStyle(fontSize: 16)),
                          Text(netTotal.toStringAsFixed(0),
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981))),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _cartItems.isEmpty ? null : _saveInvoice,
                          icon: const Icon(Icons.save),
                          label: const Text("تۆمارکردن و ناردن بۆ کۆگا"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ),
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
}
