import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/bindings/initial_binding.dart';
import 'core/constants/app_constants.dart';
import 'core/locale/app_translations.dart';
import 'core/services/settings_service.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init(AppConstants.storageName);

  final storage = GetStorage(AppConstants.storageName);
  Get.put<GetStorage>(storage, permanent: true);

  final settings = SettingsService(storage);
  await settings.init();
  Get.put<SettingsService>(settings, permanent: true);

  runApp(const EjarApp());
}

class EjarApp extends StatelessWidget {
  const EjarApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SettingsService>()) {
      InitialBinding().dependencies();
    }

    final settings = Get.find<SettingsService>();

    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      translations: AppTranslations(),
      locale: settings.locale.value,
      fallbackLocale: const Locale('en'),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode.value,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
