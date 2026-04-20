import 'package:get/get.dart';
import 'package:umeed_app/data/models/app_models.dart';
import 'package:umeed_app/data/services/firebase_service.dart';

class TreeDetailsLogic extends GetxController {
  var currentTree = Rxn<TreeModel>();
  var careLog = <ActivityModel>[].obs;
  var isLoading = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    loadTreeDetails();
  }
  
  // This is where you'll fetch data from Firebase
  Future<void> loadTreeDetails({String? treeId}) async {
    isLoading.value = true;
    
    try {
      final String? searchId = treeId ?? currentTree.value?.id;
      if (searchId != null) {
        final String nonNullId = searchId;
        currentTree.value = await FirebaseService.getTreeById(nonNullId);
        
        // Load activities for this user/tree
        final allActivities = await FirebaseService.getActivities();
        careLog.value = allActivities.where((ActivityModel a) => a.id.contains(nonNullId)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load tree details: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> logCare(String activity) async {
    if (currentTree.value == null) return;
    
    try {
      await FirebaseService.logCareActivity(currentTree.value!.id, activity);
      
      // Refresh log
      await loadTreeDetails();
      
      Get.snackbar('Success', 'Activity logged: $activity');
    } catch (e) {
      Get.snackbar('Error', 'Failed to log activity: $e');
    }
  }
  
  Future<void> removeTree() async {
    if (currentTree.value == null) return;
    
    try {
      await FirebaseService.removeTree(currentTree.value!.id);
      Get.back();
      Get.snackbar('Success', 'Tree record removed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove tree: $e');
    }
  }
}


