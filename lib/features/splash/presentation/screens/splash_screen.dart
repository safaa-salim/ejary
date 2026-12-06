import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../core/services/settings_service.dart';
import '../../../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final storage = Get.find<GetStorage>();
  final settings = Get.find<SettingsService>();
  final pinController = TextEditingController();
  final confirmController = TextEditingController();

  bool pinExists = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    pinExists = storage.read('user_pin') != null;
  }

  @override
  void dispose() {
    pinController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> createPin() async {
    final pin = pinController.text;
    final confirmation = confirmController.text;

    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      Get.snackbar('تنبيه', 'الرمز يجب أن يتكون من 4 أرقام');
      return;
    }

    if (pin != confirmation) {
      Get.snackbar('تنبيه', 'الرمزان غير متطابقين');
      return;
    }

    await storage.write('user_pin', pin);
    openHome();
  }

  void login() {
    final savedPin = storage.read('user_pin');

    if (pinController.text == savedPin) {
      openHome();
    } else {
      pinController.clear();
      Get.snackbar(
        'تنبيه',
        'رمز الدخول غير صحيح',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void openHome() {
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isArabic = settings.locale.value.languageCode == 'ar';
      final isDark = settings.themeMode.value == ThemeMode.dark;
      final primary = Theme.of(context).colorScheme.primary;

      return Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                onPressed: () => settings.changeLanguage(isArabic ? 'en' : 'ar'),
                icon: const Icon(Icons.language),
              ),
              IconButton(
                onPressed: () => settings.changeTheme(!isDark),
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              ),
            ],
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home_work_rounded, size: 85, color: primary),
                    const SizedBox(height: 12),
                    const Text(
                      'إيجاري | Ejary',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'إدارة عقاراتك بكل سهولة'
                          : 'Manage your properties easily',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 35),
                    Icon(Icons.lock_outline, size: 42, color: primary),
                    const SizedBox(height: 12),
                    Text(
                      pinExists
                          ? (isArabic ? 'تسجيل الدخول' : 'Login')
                          : (isArabic ? 'إنشاء رمز الدخول' : 'Create PIN'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _PinField(
                      controller: pinController,
                      hint: isArabic ? 'رمز الدخول' : 'PIN',
                    ),
                    if (!pinExists) ...[
                      const SizedBox(height: 14),
                      _PinField(
                        controller: confirmController,
                        hint: isArabic ? 'تأكيد رمز الدخول' : 'Confirm PIN',
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: pinExists ? login : createPin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          pinExists
                              ? (isArabic ? 'تسجيل الدخول' : 'Login')
                              : (isArabic ? 'إنشاء الرمز' : 'Create PIN'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _PinField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _PinField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: true,
      obscuringCharacter: '●',
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }
}
