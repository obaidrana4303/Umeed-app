import 'package:get/get.dart';

class NotificationsLogic extends GetxController {
  var notifications = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  void loadNotifications() {
    notifications.value = [
      {
        'title': 'New Badge Earned',
        'message': 'You just earned the "Green Thumb" badge!',
        'time': '2m ago',
        'isUnread': true,
      },
      {
        'title': 'Watering Reminder',
        'message': 'Don\'t forget to water your Mango tree today.',
        'time': '1h ago',
        'isUnread': true,
      },
      {
        'title': 'Community Update',
        'message': 'Sarah liked your post about planting Sheesham.',
        'time': 'Yesterday',
        'isUnread': false,
      },
    ];
  }
}
