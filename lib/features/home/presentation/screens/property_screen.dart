import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class PropertyScreen extends StatefulWidget {
  const PropertyScreen({super.key});

  @override
  State<PropertyScreen> createState() => _PropertyScreenState();
}

class _PropertyScreenState extends State<PropertyScreen> {
  final storage = GetStorage();
  List<Map<String, String>> properties = [];

  final name = TextEditingController();
  final address = TextEditingController();
  final rent = TextEditingController();
  String type = 'شقة';
  String period = 'شهري';

  @override
  void initState() {
    super.initState();
    loadProperties();
  }

  void loadProperties() {
    final saved = storage.read('ejary_properties');
    if (saved != null) {
      properties = List<Map<String, String>>.from(
        (saved as List).map((e) => Map<String, String>.from(e)),
      );
    }
  }

  Future<void> saveProperties() async {
    await storage.write('ejary_properties', properties);
  }

  Future<void> addProperty() async {
    name.clear();
    address.clear();
    rent.clear();
    type = 'شقة';
    period = 'شهري';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('إضافة عقار'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم العقار')),
                TextField(controller: address, decoration: const InputDecoration(labelText: 'العنوان')),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'نوع العقار'),
                  items: ['شقة', 'منزل', 'محل', 'عمارة', 'أرض']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialog(() => type = v!),
                ),
                TextField(controller: rent, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قيمة الإيجار')),
                DropdownButtonFormField<String>(
                  initialValue: period,
                  decoration: const InputDecoration(labelText: 'فترة الإيجار'),
                  items: ['شهري', 'سنوي']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialog(() => period = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty || address.text.trim().isEmpty || rent.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      properties.add({
        'name': name.text.trim(),
        'address': address.text.trim(),
        'type': type,
        'rent': rent.text.trim(),
        'period': period,
      });
      await saveProperties();
      if (mounted) setState(() {});
    }
  }

  Future<void> deleteProperty(int i) async {
    properties.removeAt(i);
    await saveProperties();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('العقارات')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addProperty,
        icon: const Icon(Icons.add),
        label: const Text('إضافة عقار'),
      ),
      body: properties.isEmpty
          ? const Center(child: Text('لا توجد عقارات. اضغطي إضافة عقار للبدء.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: properties.length,
              itemBuilder: (context, i) {
                final p = properties[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.home_work_outlined),
                    title: Text(p['name'] ?? ''),
                    subtitle: Text('${p['type']} • ${p['address']}\nالإيجار: ${p['rent']} ${p['period']}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => deleteProperty(i),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
