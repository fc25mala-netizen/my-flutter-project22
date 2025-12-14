import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/data_models.dart';
import '../services/medicine_service.dart';

class AddMedicineDialog extends StatefulWidget {
  final Function onSave; // بۆ ئەوەی شاشەکە نوێ بکەینەوە دوای سەیڤ

  const AddMedicineDialog({super.key, required this.onSave});

  @override
  State<AddMedicineDialog> createState() => _AddMedicineDialogState();
}

class _AddMedicineDialogState extends State<AddMedicineDialog> {
  final _formKey = GlobalKey<FormState>();
  final _service = MedicineService();

  // کۆنتڕۆڵکەرەکان
  final _barcodeController = TextEditingController();
  final _nameTradeController = TextEditingController();
  final _nameScientificController = TextEditingController();
  final _packSizeController = TextEditingController(text: "1");
  final _alertController = TextEditingController(text: "10");

  List<Category> _categories = [];
  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  // هێنانی لیست
  Future<void> _loadCategories() async {
    final cats = await _service.getCategories();
    setState(() {
      _categories = cats;
      if (cats.isNotEmpty) _selectedCategoryId = cats.first.id;
    });
  }

  // زیادکردنی جۆری نوێ
  Future<void> _addNewCategory() async {
    TextEditingController catController = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("زیادکردنی جۆر"),
        content: TextField(
          controller: catController,
          decoration:
              const InputDecoration(hintText: "ناوی جۆر (مەسەلەن: حەب)"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("پەشیمانم")),
          ElevatedButton(
            onPressed: () async {
              if (catController.text.isNotEmpty) {
                await _service.addCategory(catController.text);
                if (!mounted) return;
                Navigator.pop(context);
                _loadCategories(); // نوێکردنەوەی لیست
              }
            },
            child: const Text("زیادکردن"),
          )
        ],
      ),
    );
  }

  // سەیڤکردنی دەرمان
  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final medicine = Medicine(
        primaryBarcode: _barcodeController.text,
        nameTrade: _nameTradeController.text,
        nameScientific: _nameScientificController.text,
        categoryId: _selectedCategoryId,
        packSize: int.tryParse(_packSizeController.text) ?? 1,
        minStockAlert: int.tryParse(_alertController.text) ?? 10,
        // imagePath: ... (دواتر دەتوانین وێنە زیاد بکەین)
      );

      await _service.addMedicine(medicine);

      if (mounted) {
        Navigator.pop(context); // داخستنی پەنجەرە
        widget.onSave(); // نوێکردنەوەی شاشەی سەرەکی
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("بە سەرکەوتوویی زیادکرا"),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("هەڵە: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: const Color(0xFF16181D),
      child: Container(
        width: 500, // پانی پەنجەرەکە
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // سەرێ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("زیادکردنی دەرمان",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.grey)),
                ],
              ),
              const Divider(color: Colors.white10),
              const SizedBox(height: 20),

              // ناوەڕۆکی فۆرم
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _barcodeController,
                      decoration: const InputDecoration(
                          labelText: "بارکۆد", prefixIcon: Icon(Icons.qr_code)),
                      validator: (val) => val!.isEmpty ? "پێویستە" : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      // لێرە دەتوانین دواتر ژمارەی هەڕەمەکی دروست بکەین
                      _barcodeController.text =
                          "SYS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}";
                    },
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text("دروستکردن"),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _nameTradeController,
                decoration: const InputDecoration(
                    labelText: "ناوی بازرگانی (Trade Name)",
                    prefixIcon: Icon(Icons.medication)),
                validator: (val) => val!.isEmpty ? "پێویستە" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _nameScientificController,
                decoration: const InputDecoration(
                    labelText: "ناوی زانستی (Scientific Name)",
                    prefixIcon: Icon(Icons.science)),
              ),
              const SizedBox(height: 15),

              // جۆر و پاکەت
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedCategoryId,
                      dropdownColor: const Color(0xFF1A1D24),
                      decoration: InputDecoration(
                        labelText: "جۆر",
                        prefixIcon: const Icon(Icons.category),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: Color(0xFF10B981)),
                          onPressed: _addNewCategory,
                        ),
                      ),
                      items: _categories
                          .map((cat) => DropdownMenuItem(
                              value: cat.id, child: Text(cat.name)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _selectedCategoryId = val),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _packSizeController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                          labelText: "ژ. شریتی پاکەت",
                          helperText: "1 = یەک پارچە"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _alertController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: "ئاگادارکردنەوەی کەمبوون",
                    prefixIcon: Icon(Icons.notifications_active)),
              ),

              const SizedBox(height: 30),

              // دوگمەی سەیڤ
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMedicine,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.black),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("پاشەکەوتکردن",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
