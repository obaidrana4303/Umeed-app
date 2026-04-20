import 'package:get/get.dart';

class CommunityLogic extends GetxController {
  var posts = <Map<String, dynamic>>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    loadPosts();
  }

  void loadPosts() {
    posts.value = [
      {
        'title': 'Urgent: Green Park Neem',
        'subtitle': 'Needs watering',
        'actionText': "I'll help",
        'type': 'urgent',
      },
      {
        'title': 'Community Drive: Sunday',
        'subtitle': 'Planting 50 saplings in Zone B',
        'actionText': "Join Event",
        'type': 'event',
      },
      {
        'title': 'New Milestone: 1000 Trees!',
        'subtitle': 'We reached our monthly goal.',
        'actionText': "Celebrate",
        'type': 'info',
      },
    ];
  }
}
