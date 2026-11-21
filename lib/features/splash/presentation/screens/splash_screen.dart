import '../../../../routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../core/services/settings_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final settings = Get.find<SettingsService>();
  final storage = GetStorage();

  final pinController = TextEditingController();
  final confirmController = TextEditingController();

  bool pinCreated = false;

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
      Get.snackbar(
        'تنبيه',
        'يجب إدخال رمز مكون من 4 أرقام',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (pin != confirmation) {
      Get.snackbar(
        'تنبيه',
        'الرمزان غير متطابقين',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    await storage.write('user_pin', pin);

    if (!mounted) return;

    setState(() => pinCreated = true);

    Get.snackbar(
      'إيجاري',
      'تم إنشاء رمز PIN بنجاح',
      snackPosition: SnackPosition.BOTTOM,
    );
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
            elevation: 0,
            actions: [
              IconButton(
                tooltip: isArabic ? 'English' : 'العربية',
                onPressed: () {
                  settings.changeLanguage(isArabic ? 'en' : 'ar');
                },
                icon: const Icon(Icons.language_rounded),
              ),
              IconButton(
                tooltip: isDark
                    ? (isArabic ? 'الوضع النهاري' : 'Light mode')
                    : (isArabic ? 'الوضع الليلي' : 'Dark mode'),
                onPressed: () {
                  settings.changeTheme(!isDark);
                },
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home_work_rounded,
                      size: 85,
                      color: primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ejary | إيجاري',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'منصتك للبحث عن العقار المناسب'
                          : 'Find the right property for you',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    Icon(
                      pinCreated
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      size: 45,
                      color: primary,
                    ),
                    const SizedBox(height: 14),

                    Text(
                      pinCreated
                          ? (isArabic
                              ? 'تم إنشاء رمزك بنجاح'
                              : 'Your PIN has been created')
                          : (isArabic
                              ? 'إنشاء رمز الأمان'
                              : 'Create Security PIN'),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (!pinCreated) ...[
                      Text(
                        isArabic
                            ? 'اختر رمزاً سرياً مكوناً من 4 أرقام'
                            : 'Choose a 4-digit PIN',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),

                      _PinField(
                        controller: pinController,
                        hint: isArabic ? 'الرمز الجديد' : 'New PIN',
                      ),
                      const SizedBox(height: 14),

                      _PinField(
                        controller: confirmController,
                        hint: isArabic ? 'تأكيد الرمز' : 'Confirm PIN',
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: createPin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            isArabic ? 'تأكيد الرمز' : 'Confirm PIN',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        isArabic
                            ? 'أصبح رمز الأمان جاهزاً'
                            : 'Your security PIN is ready',
                      ),
                    ],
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

  const _PinField({
    required this.controller,
    required this.hint,
  });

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

