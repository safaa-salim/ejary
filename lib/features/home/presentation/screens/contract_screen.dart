import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ContractScreen extends StatefulWidget {
  const ContractScreen({super.key});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  final storage = GetStorage();
  List<Map<String, String>> contracts = [];

  final labels = [
    'اسم المؤجر',
    'اسم المستأجر',
    'رقم هوية المستأجر',
    'رقم هاتف المستأجر',
    'نوع العقار',
    'عنوان العقار',
    'قيمة الإيجار',
    'طريقة الدفع',
    'تاريخ بداية العقد',
    'تاريخ نهاية العقد',
    'اسم الشاهد الأول',
    'اسم الشاهد الثاني',
    'الشروط الإضافية',
  ];

  @override
  void initState() {
    super.initState();
    final saved = storage.read('ejary_contracts');
    if (saved != null) {
      contracts = List<Map<String, String>>.from(
        (saved as List).map((e) => Map<String, String>.from(e)),
      );
    }
  }

  Future<void> persist() async {
    await storage.write('ejary_contracts', contracts);
  }

  Future<void> addContract() async {
    final controllers = {
      for (final label in labels) label: TextEditingController(),
    };

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنشاء عقد إيجار'),
        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: labels.map((label) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: controllers[label],
                    maxLines: label == 'الشروط الإضافية' ? 4 : 1,
                    decoration: InputDecoration(labelText: label),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controllers['اسم المستأجر']!.text.trim().isEmpty ||
                  controllers['عنوان العقار']!.text.trim().isEmpty ||
                  controllers['قيمة الإيجار']!.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('حفظ العقد'),
          ),
        ],
      ),
    );

    if (result == true) {
      contracts.add({
        for (final label in labels)
          label: controllers[label]!.text.trim(),
      });
      await persist();
      if (mounted) setState(() {});
    }

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> printContract(Map<String, String> data) async {
    final fontData = await rootBundle.load('assets/fonts/tahoma.ttf');
    final arabicFont = pw.Font.ttf(fontData);
    final pdf = pw.Document();

    final rows = labels
        .where((label) => label != 'الشروط الإضافية')
        .map((label) => [
              label,
              data[label] ?? '',
            ])
        .toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(38),
        theme: pw.ThemeData.withFont(
          base: arabicFont,
          bold: arabicFont,
        ),
        build: (context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Center(
                  child: pw.Text(
                    'عقد إيجار',
                    style: pw.TextStyle(
                      font: arabicFont,
                      fontSize: 23,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'تم الاتفاق بين الطرفين الموضحة بياناتهما أدناه على تأجير العقار وفق البيانات والشروط التالية:',
                  style: pw.TextStyle(font: arabicFont, fontSize: 12),
                ),
                pw.SizedBox(height: 15),
                pw.Table(
                  border: pw.TableBorder.all(width: 0.7),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(2),
                    1: const pw.FlexColumnWidth(3),
                  },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey300,
                      ),
                      children: [
                        _pdfCell('البيان', arabicFont, bold: true),
                        _pdfCell('التفاصيل', arabicFont, bold: true),
                      ],
                    ),
                    ...rows.map(
                      (row) => pw.TableRow(
                        children: [
                          _pdfCell(row[0], arabicFont),
                          _pdfCell(row[1], arabicFont),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 18),
                pw.Text(
                  'الشروط الإضافية:',
                  style: pw.TextStyle(
                    font: arabicFont,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Container(
                  height: 100,
                  width: double.infinity,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(
                    data['الشروط الإضافية'] ?? '',
                    style: pw.TextStyle(font: arabicFont, fontSize: 12),
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'التوقيعات:',
                  style: pw.TextStyle(
                    font: arabicFont,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text('المؤجر', style: pw.TextStyle(font: arabicFont)),
                          pw.SizedBox(height: 40),
                          pw.Divider(),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 25),
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text('المستأجر', style: pw.TextStyle(font: arabicFont)),
                          pw.SizedBox(height: 40),
                          pw.Divider(),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 15),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text('الشاهد الأول', style: pw.TextStyle(font: arabicFont)),
                          pw.SizedBox(height: 30),
                          pw.Divider(),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 25),
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text('الشاهد الثاني', style: pw.TextStyle(font: arabicFont)),
                          pw.SizedBox(height: 30),
                          pw.Divider(),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 15),
                pw.Text(
                  'تم تحرير هذا العقد من نسختين، لكل طرف نسخة للعمل بموجبها.',
                  style: pw.TextStyle(font: arabicFont, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  pw.Widget _pdfCell(String text, pw.Font font, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(7),
      child: pw.Directionality(
        textDirection: pw.TextDirection.rtl,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            font: font,
            fontSize: 11,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Future<void> deleteContract(int index) async {
    contracts.removeAt(index);
    await persist();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('العقود')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addContract,
        icon: const Icon(Icons.add),
        label: const Text('إنشاء عقد'),
      ),
      body: contracts.isEmpty
          ? const Center(child: Text('لا توجد عقود مسجلة'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: contracts.length,
              itemBuilder: (context, index) {
                final contract = contracts[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(contract['اسم المستأجر'] ?? ''),
                    subtitle: Text(
                      '${contract['عنوان العقار']}\n'
                      'الإيجار: ${contract['قيمة الإيجار']}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'print') printContract(contract);
                        if (value == 'delete') deleteContract(index);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'print',
                          child: Text('عرض / طباعة PDF'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف العقد'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
