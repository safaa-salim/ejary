import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/splash/presentation/bindings/splash_binding.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/property_screen.dart';
import '../features/home/presentation/screens/contract_screen.dart';
import '../features/home/presentation/screens/payment_screen.dart';
import '../features/home/presentation/screens/section_screen.dart';
import '../features/home/presentation/screens/settings_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
    ),
    GetPage(
      name: AppRoutes.properties,
      page: () => const PropertyScreen(),
    ),
    GetPage(
      name: AppRoutes.tenants,
      page: () => const SectionScreen(
        title: 'المستأجرون',
        icon: Icons.people_alt,
        storageKey: 'ejary_tenants',
        fields: ['اسم المستأجر', 'رقم الهاتف', 'رقم الهوية', 'العنوان'],
      ),
    ),
    GetPage(
      name: AppRoutes.contracts,
      page: () => const ContractScreen(),
    ),
    GetPage(
      name: AppRoutes.payments,
      page: () => const PaymentScreen(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}
