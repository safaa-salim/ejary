import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsService>();

    return Obx(() {
      final isArabic = settings.locale.value.languageCode == 'ar';
      final isDark = settings.themeMode.value == ThemeMode.dark;

      return Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('اللغة'),
              subtitle: Text(isArabic ? 'العربية' : 'English'),
              trailing: const Icon(Icons.swap_horiz),
              onTap: () => settings.changeLanguage(isArabic ? 'en' : 'ar'),
            ),
            const Divider(),
            ListTile(
              leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
              title: const Text('المظهر'),
              subtitle: Text(isDark ? 'الوضع الليلي' : 'الوضع النهاري'),
              trailing: Switch(
                value: isDark,
                onChanged: settings.changeTheme,
              ),
            ),
          ],
        ),
      );
    });
  }
}
