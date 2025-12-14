import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/data_models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<User> _users = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    final result = await db.query('Users');
    if (mounted) {
      setState(() {
        _users = result.map((json) => User.fromMap(json)).toList();
        _isLoading = false;
      });
    }
  }

  void _showAddUserDialog() {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final nameController = TextEditingController();
    bool canDiscount = false;
    bool canDelete = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          backgroundColor: const Color(0xFF16181D),
          title: const Text("زیادکردنی کارمەند",
              style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "ناوی تەواو")),
                const SizedBox(height: 10),
                TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                        labelText: "ناوی بەکارهێنەر (Username)")),
                const SizedBox(height: 10),
                TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "وشەی نهێنی")),
                const SizedBox(height: 20),
                const Text("دەسەڵاتەکان:",
                    style: TextStyle(color: Colors.grey)),
                CheckboxListTile(
                  title: const Text("دەتوانێت داشکاندن بکات؟",
                      style: TextStyle(color: Colors.white)),
                  value: canDiscount,
                  onChanged: (val) => setStateDialog(() => canDiscount = val!),
                ),
                CheckboxListTile(
                  title: const Text("دەتوانێت وەسڵ بسڕێتەوە؟",
                      style: TextStyle(color: Colors.white)),
                  value: canDelete,
                  onChanged: (val) => setStateDialog(() => canDelete = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("پەشیمانم")),
            ElevatedButton(
              onPressed: () async {
                final currentContext = ctx;
                final scaffoldMessenger = ScaffoldMessenger.of(this.context);
                if (usernameController.text.isNotEmpty &&
                    passwordController.text.isNotEmpty) {
                  final dbHelper = DatabaseHelper.instance;
                  final db = await dbHelper.database;

                  await db.insert('Users', {
                    'username': usernameController.text,
                    'password_hash': passwordController.text,
                    'full_name': nameController.text,
                    'role': 'user',
                    'can_discount': canDiscount ? 1 : 0,
                    'can_delete_invoice': canDelete ? 1 : 0,
                  });

                  if (currentContext.mounted) {
                    Navigator.pop(currentContext);
                    _loadUsers();
                    scaffoldMessenger.showSnackBar(const SnackBar(
                        content: Text("کارمەند زیادکرا"),
                        backgroundColor: Colors.green));
                  }
                }
              },
              child: const Text("زیادکردن"),
            )
          ],
        );
      }),
    );
  }

  Future<void> _backupDatabase() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dbFolder.path, 'pos_system.db');

      final backupFolder = await getDownloadsDirectory();
      final targetDir = backupFolder ?? dbFolder;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupPath = p.join(targetDir.path, 'pos_backup_$timestamp.db');

      final File sourceFile = File(dbPath);
      await sourceFile.copy(backupPath);

      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
              content: Text("باک ئەپ لەم شوێنە سەیڤ کرا:\n$backupPath"),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5)),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
            SnackBar(content: Text("هەڵە: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text("بەڕێوەبردنی داتا",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 20),
                Card(
                  color: const Color(0xFF16181D),
                  child: ListTile(
                    leading: const Icon(Icons.backup, color: Colors.blue),
                    title: const Text("دروستکردنی کۆپی یەدەگ (Backup)",
                        style: TextStyle(color: Colors.white)),
                    subtitle: const Text("هەموو داتاکان دەپارێزێت"),
                    trailing: IconButton(
                      onPressed: _backupDatabase,
                      icon: const Icon(Icons.backup),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: const Color(0xFF16181D),
                  child: ListTile(
                    leading: const Icon(Icons.print, color: Colors.orange),
                    title: const Text("ڕێکخستنی پرینتەر",
                        style: TextStyle(color: Colors.white)),
                    subtitle: const Text("پرینتەری سەرەکی: EPSON TM-T20"),
                    trailing: IconButton(
                        icon: const Icon(Icons.settings), onPressed: () {}),
                  ),
                ),
                const SizedBox(height: 10),
                const Card(
                  color: Color(0xFF16181D),
                  child: ListTile(
                    leading: Icon(Icons.info, color: Colors.grey),
                    title: Text("وەشانی بەرنامە",
                        style: TextStyle(color: Colors.white)),
                    trailing: Text("v1.0.0 (Desktop Edition)",
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF16181D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("لیستی کارمەندان",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      IconButton(
                        onPressed: _showAddUserDialog,
                        icon: const Icon(Icons.person_add,
                            color: Color(0xFF10B981)),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                            itemCount: _users.length,
                            separatorBuilder: (c, i) =>
                                const Divider(color: Colors.white10),
                            itemBuilder: (context, index) {
                              final user = _users[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: user.role == 'admin'
                                      ? Colors.redAccent
                                      : Colors.blueAccent,
                                  child: Icon(
                                      user.role == 'admin'
                                          ? Icons.admin_panel_settings
                                          : Icons.person,
                                      color: Colors.white),
                                ),
                                title: Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user.fullName,
                                          style: const TextStyle(color: Colors.white)),
                                      Text(
                                          "@${user.username} (${user.role})",
                                          style: const TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                trailing: user.username == 'admin'
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () async {
                                          final dbHelper =
                                              DatabaseHelper.instance;
                                          final db = await dbHelper.database;
                                          await db.delete('Users',
                                              where: 'id = ?',
                                              whereArgs: [user.id]);
                                          _loadUsers();
                                        },
                                      ),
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
}
