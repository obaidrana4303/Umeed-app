import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:get/get.dart';
import 'package:umeed_app/data/repositories/auth_repository_impl.dart';

import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/data/models/campaign_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeLogic extends GetxController {
  bool get isOrganizer => UserController.to.user?.role == 'Organizer';
  final AuthRepositoryImpl _authRepository = Get.find<AuthRepositoryImpl>();
  var userName = ''.obs;
  var co2Saved = 127.0.obs;
  var totalTrees = 47.obs;

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'GOOD MORNING';
    } else if (hour < 18) {
      return 'GOOD AFTERNOON';
    } else {
      return 'GOOD EVENING';
    }
  }

  var todaysTasks = <Map<String, dynamic>>[].obs;
  var activeCampaigns = <CampaignModel>[].obs;
  var isLoading = false.obs;

  var metrics = <Map<String, String>>[].obs;
  var quickActions = <Map<String, dynamic>>[].obs;
  var secondaryActions = <Map<String, dynamic>>[].obs;

  var activeTab = 0.obs;

  void changeTab(int index) {
    activeTab.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;

    // Fetch user
    final result = await _authRepository.getCurrentUser();
    result.fold(
      (failure) {
        print('Error fetching user: ${failure.message}');
        userName.value = 'User';
      },
      (user) {
        print('User fetched from Firestore: ${user.name}');
        userName.value = user.name ?? 'User';
        if (isOrganizer) {
          _fetchActiveCampaigns(user.uid);
        }
      },
    );

    await Future.delayed(const Duration(milliseconds: 500));

    // Populate with JSON data structure
    metrics.value = [
      {'value': '127kg', 'label': 'CO₂ Saved'},
      {'value': '47', 'label': 'Trees'},
    ];

    quickActions.value = isOrganizer 
    ? [
      {
        'text': 'Create',
        'icon': '➕',
        'route': AppRoutes.createCampaign,
        'type': 'primary',
      },
      {
        'text': 'Map',
        'icon': '📍',
        'route': AppRoutes.smartMap,
        'type': 'secondary',
      },
    ] : [
      {
        'text': 'Plant',
        'icon': '🌱',
        'route': AppRoutes.plant,
        'type': 'primary',
      },
      {
        'text': 'Map',
        'icon': '📍',
        'route': AppRoutes.smartMap,
        'type': 'secondary',
      },
    ];

    secondaryActions.value = [
      {
        'text': 'My Trees',
        'icon': '🌳',
        'route': AppRoutes.myTrees,
        'type': 'ghost',
      },
      {
        'text': 'Impact',
        'icon': '📊',
        'route': AppRoutes.impact,
        'type': 'ghost',
      },
    ];

    todaysTasks.value = _getDummyTasks();
    isLoading.value = false;
  }

  Future<void> completeTask(String taskId) async {
    // Simulate completion
    todaysTasks.removeWhere((task) => task['id'] == taskId);
    SnackbarUtils.showSuccess('Task Complete', 'Great job! Keep it up. 🌱');
  }

  List<Map<String, dynamic>> _getDummyTasks() {
    return [
      {
        'id': 'T001',
        'title': 'Water Tree',
        'description': 'Your Sheesham tree needs water today!',
        'status': 'pending',
        'icon': '⚫'
      },
    ];
  }

  Future<void> _fetchActiveCampaigns(String uid) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('campaigns')
          .where('createdBy', isEqualTo: uid)
          .where('status', isEqualTo: 'Active')
          .limit(3)
          .get();
      
      activeCampaigns.value = snapshot.docs
          .map((doc) => CampaignModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error fetching active campaigns: $e');
    }
  }
}
