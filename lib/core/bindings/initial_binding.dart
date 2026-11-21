import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../services/settings_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<SettingsService>()) {
      final GetStorage? storage = Get.isRegistered<GetStorage>()
          ? Get.find<GetStorage>()
          : null;

      Get.put<SettingsService>(
        SettingsService(storage)..init(),
        permanent: true,
      );
    }
  }
}
