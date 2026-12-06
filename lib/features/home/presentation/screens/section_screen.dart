import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class SectionScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final String storageKey;
  final List<String> fields;

  const SectionScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.storageKey,
    required this.fields,
  });

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  final storage = GetStorage();
  List<Map<String, String>> records = [];

  @override
  void initState() {
    super.initState();
    final saved = storage.read(widget.storageKey);
    if (saved != null) {
      records = List<Map<String, String>>.from(
        (saved as List).map((e) => Map<String, String>.from(e)),
      );
    }
  }

  Future<void> persist() async {
    await storage.write(widget.storageKey, records);
  }

  Future<void> addRecord() async {
    final controllers = <String, TextEditingController>{
      for (final field in widget.fields) field: TextEditingController(),
    };

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('إضافة ${widget.title}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: controllers[field],
                  decoration: InputDecoration(labelText: field),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (controllers.values.any((c) => c.text.trim().isEmpty)) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result == true) {
      records.add({
        for (final field in widget.fields)
          field: controllers[field]!.text.trim(),
      });
      await persist();
      if (mounted) setState(() {});
    }

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> deleteRecord(int index) async {
    records.removeAt(index);
    await persist();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addRecord,
        icon: const Icon(Icons.add),
        label: Text('إضافة ${widget.title}'),
      ),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, size: 48, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 14),
                    Text('لا توجد بيانات ${widget.title}'),
                    const SizedBox(height: 8),
                    const Text('اضغطي زر الإضافة لتسجيل بيانات جديدة'),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                final values = widget.fields
                    .map((f) => '$f: ${record[f] ?? ''}')
                    .join('\n');
                return Card(
                  child: ListTile(
                    leading: Icon(widget.icon),
                    title: Text(record[widget.fields.first] ?? ''),
                    subtitle: Text(values),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => deleteRecord(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
