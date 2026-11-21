import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsService extends GetxService {
  final GetStorage? _storage;

  SettingsService([this._storage]);

  final Rx<Locale> locale = const Locale('ar').obs;
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  Future<SettingsService> init() async {
    final savedLanguage = _storage?.read<String>('language') ?? 'ar';
    final savedTheme = _storage?.read<String>('theme') ?? 'light';

    locale.value = Locale(savedLanguage);
    themeMode.value =
        savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;

    return this;
  }

  Future<void> changeLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') return;

    locale.value = Locale(languageCode);
    Get.updateLocale(locale.value);

    await _storage?.write('language', languageCode);
  }

  Future<void> changeTheme(bool isDark) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;

    Get.changeThemeMode(themeMode.value);

    await _storage?.write('theme', isDark ? 'dark' : 'light');
  }

  bool get isDark => themeMode.value == ThemeMode.dark;
}
