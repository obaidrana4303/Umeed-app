import 'package:get/get.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';

class StartupLogic extends GetxController {
  RxBool isSwitched = true.obs;
  RxInt activePageIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Try loading user if already logged in
    try {
      final userController = Get.find<UserController>();
      userController.loadCurrentUser();
    } catch (_) {}
  }

  void changeTheme(bool value) {
    isSwitched.value = value;
  }
}
