import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _HomeItem('العقارات', Icons.home_work_rounded, AppRoutes.properties),
      _HomeItem('المستأجرون', Icons.people_alt_rounded, AppRoutes.tenants),
      _HomeItem('العقود', Icons.description_rounded, AppRoutes.contracts),
      _HomeItem('المدفوعات', Icons.payments_rounded, AppRoutes.payments),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('إيجاري'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('مرحباً بك 👋',
                              style: TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('إدارة أملاكك ومتابعة الإيجارات'),
                        ],
                      ),
                    ),
                    Icon(Icons.home_work_rounded,
                        size: 34, color: Theme.of(context).colorScheme.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('لوحة التحكم',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              itemCount: items.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 145,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Get.toNamed(item.route),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 32,
                            color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 10),
                        Text(item.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.settings_outlined, size: 25),
                title: const Text('الإعدادات'),
                subtitle: const Text('اللغة والمظهر'),
                onTap: () => Get.toNamed(AppRoutes.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeItem {
  final String title;
  final IconData icon;
  final String route;
  _HomeItem(this.title, this.icon, this.route);
}
