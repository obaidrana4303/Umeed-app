import 'package:get/get.dart';

class ProfileLogic extends GetxController {
  var settingsItems = <Map<String, dynamic>>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    loadProfileData();
  }
  
  void loadProfileData() {
    settingsItems.value = [
      {'title': 'Edit Profile', 'route': '/editProfile'},
      {'title': 'Notifications', 'route': '/notifications'},
      {'title': 'About', 'route': '/about'},
    ];
  }
}

