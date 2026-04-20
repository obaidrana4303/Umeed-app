import 'package:get/get.dart';

class ThemeController extends GetxController {
  // Global state for theme (default to Dark Mode)
  RxBool isDark = true.obs;

  void toggleTheme() {
    isDark.value = !isDark.value;
  }
}
