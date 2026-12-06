import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../core/constants/app_constants.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final GetStorage storage;

  final fields = [
    'اسم المستأجر',
    'العقار',
    'المبلغ المستحق',
    'كم دفع',
  ];

  List<List<TextEditingController>> rows = [];

  @override
  void initState() {
    super.initState();
    storage = GetStorage(AppConstants.storageName);
    loadPayments();
  }

  void loadPayments() {
    final saved = storage.read('ejary_payments');

    if (saved != null && (saved as List).isNotEmpty) {
      for (final item in saved) {
        final payment = Map<String, String>.from(item);

        rows.add([
          TextEditingController(
            text: payment['اسم المستأجر'] ?? '',
          ),
          TextEditingController(
            text: payment['العقار'] ?? '',
          ),
          TextEditingController(
            text: payment['المبلغ المستحق'] ?? '',
          ),
          TextEditingController(
            text: payment['كم دفع'] ??
                payment['المبلغ'] ??
                '0',
          ),
        ]);
      }
    } else {
      addEmptyRow(notify: false);
    }
  }

  void addEmptyRow({bool notify = true}) {
    rows.add([
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
      TextEditingController(text: '0'),
    ]);

    if (notify && mounted) {
      setState(() {});
    }
  }

  double number(String value) {
    return double.tryParse(
          value.replaceAll(',', '').trim(),
        ) ??
        0;
  }

  String formatAmount(double value) {
    if (value == 0) return '0';

    String text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2);

    final parts = text.split('.');
    final integer = parts[0];
    final decimal = parts.length > 1 ? '.${parts[1]}' : '';

    final formatted = integer.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return '$formatted$decimal';
  }

  double remaining(int index) {
    final due = number(rows[index][2].text);
    final paid = number(rows[index][3].text);

    final result = due - paid;

    return result > 0 ? result : 0;
  }

  Future<void> savePayments() async {
    final data = rows
        .map((row) => {
              'اسم المستأجر': row[0].text.trim(),
              'العقار': row[1].text.trim(),
              'المبلغ المستحق': row[2].text.trim(),
              'كم دفع': row[3].text.trim(),
              'المتبقي': formatAmount(
                number(row[2].text) - number(row[3].text),
              ),
            })
        .where(
          (payment) =>
              payment.values.any((value) => value.isNotEmpty),
        )
        .toList();

    await storage.write('ejary_payments', data);
  }

  void deleteRow(int index) {
    for (final controller in rows[index]) {
      controller.dispose();
    }

    rows.removeAt(index);

    if (rows.isEmpty) {
      addEmptyRow(notify: false);
    }

    savePayments();
    setState(() {});
  }

  Widget inputCell(
    TextEditingController controller, {
    double width = 160,
    bool numeric = false,
    VoidCallback? onChanged,
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        onChanged: (_) {
          setState(() {});
          savePayments();
          onChanged?.call();
        },
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 12,
          ),
          isDense: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final row in rows) {
      for (final controller in row) {
        controller.dispose();
      }
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المدفوعات'),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => addEmptyRow(),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة صف'),
                ),
                const SizedBox(width: 15),
                Text('عدد السجلات: ${rows.length}'),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    Theme.of(context).colorScheme.primaryContainer,
                  ),
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('اسم المستأجر')),
                    DataColumn(label: Text('العقار')),
                    DataColumn(label: Text('المبلغ المستحق')),
                    DataColumn(label: Text('كم دفع')),
                    DataColumn(label: Text('المتبقي')),
                    DataColumn(label: Text('حذف')),
                  ],
                  rows: [
                    for (int i = 0; i < rows.length; i++)
                      DataRow(
                        cells: [
                          DataCell(
                            inputCell(rows[i][0]),
                          ),
                          DataCell(
                            inputCell(rows[i][1]),
                          ),
                          DataCell(
                            inputCell(
                              rows[i][2],
                              numeric: true,
                            ),
                          ),
                          DataCell(
                            inputCell(
                              rows[i][3],
                              numeric: true,
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 130,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  formatAmount(remaining(i)),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            IconButton(
                              tooltip: 'حذف الصف',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => deleteRow(i),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
