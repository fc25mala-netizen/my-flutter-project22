import 'package:flutter/material.dart';
import '../../../core/models/data_models.dart';
import '../services/medicine_service.dart';
import '../widgets/add_medicine_dialog.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _service = MedicineService();
  List<Medicine> _medicines = [];
  List<Medicine> _filteredMedicines = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _service.getAllMedicines();
    setState(() {
      _medicines = data;
      _filteredMedicines = data; // سەرەتا هەمووی نیشان بدە
      _isLoading = false;
    });
  }

  void _filterMedicines(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredMedicines = _medicines;
      } else {
        _filteredMedicines = _medicines.where((med) {
          return med.nameTrade.toLowerCase().contains(query.toLowerCase()) ||
              med.primaryBarcode.contains(query);
        }).toList();
      }
    });
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddMedicineDialog(onSave: _loadData),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // باکگراوند لە main_layout وەردەگرێت
      body: Column(
        children: [
          // بەشی گەڕان و دوگمەکان
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterMedicines,
                    decoration: InputDecoration(
                      hintText: "گەڕان بەپێی ناو یان بارکۆد...",
                      prefixIcon: const Icon(Icons.search),
                      fillColor: const Color(0xFF16181D),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _showAddDialog,
                  icon: const Icon(Icons.add),
                  label: const Text("زیادکردنی دەرمان"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 18),
                  ),
                ),
              ],
            ),
          ),

          // لیستی دەرمانەکان
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredMedicines.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.medication_liquid,
                                size: 80, color: Colors.grey),
                            const SizedBox(height: 10),
                            const Text("هیچ دەرمانێک نەدۆزرایەوە",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 18)),
                            TextButton(
                                onPressed: _showAddDialog,
                                child: const Text("یەکەم دەرمان زیاد بکە"))
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 300, // پانی هەر کارتێک
                          childAspectRatio: 1.2, // ڕێژەی بەرزی بۆ پانی
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: _filteredMedicines.length,
                        itemBuilder: (context, index) {
                          final med = _filteredMedicines[index];
                          return _buildMedicineCard(med);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineCard(Medicine med) {
    return Card(
      elevation: 4,
      color: const Color(0xFF16181D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withAlpha(13)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF1A1D24),
                  child: Icon(Icons.medical_services, color: Color(0xFF10B981)),
                ),
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'edit', child: Text("دەستکاری")),
                    PopupMenuItem(
                      value: 'delete',
                      child: const Text("سڕینەوە",
                          style: TextStyle(color: Colors.red)),
                      onTap: () async {
                        // لێرە تەنها دوپاتکردنەوە دەکەین
                        Future.delayed(Duration.zero, () async {
                          await _service.deleteMedicine(med.id!);
                          _loadData();
                        });
                      },
                    ),
                  ],
                )
              ],
            ),
            const Spacer(),
            Text(
              med.nameTrade,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              med.primaryBarcode,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withAlpha(51),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "پاکەت: ${med.packSize} پارچە",
                style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
