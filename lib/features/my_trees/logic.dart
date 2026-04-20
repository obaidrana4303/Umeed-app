import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';

class MyTreesLogic extends GetxController {
  bool get isOrganizer => UserController.to.user?.role == 'Organizer';
  var selectedTab = 0.obs;
  var trees = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  
  // Real-time counts
  var totalCount = 0.obs;
  var healthyCount = 0.obs;
  var careCount = 0.obs;
  
  @override
  void onInit() {
    super.onInit();
    loadTrees();
  }
  
  void changeTab(int index) {
    selectedTab.value = index;
  }
  
  Future<void> loadTrees() async {
    isLoading.value = true;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        trees.clear();
        isLoading.value = false;
        return;
      }

      QuerySnapshot<Map<String, dynamic>> snapshot;

      if (isOrganizer) {
        // 1. Fetch campaigns created by this organizer
        final campaignSnap = await FirebaseFirestore.instance
            .collection('campaigns')
            .where('createdBy', isEqualTo: user.uid)
            .get();
        
        final campaignIds = campaignSnap.docs.map((doc) => doc.id).toList();

        if (campaignIds.isEmpty) {
          trees.clear();
          totalCount.value = 0;
          isLoading.value = false;
          return;
        }

        // 2. Fetch all trees under these campaigns
        // Note: 'whereIn' limit is 30.
        snapshot = await FirebaseFirestore.instance
            .collection('planting_records')
            .where('campaignId', whereIn: campaignIds.take(30).toList())
            .get();
      } else {
        // Volunteer: Show only their own trees
        snapshot = await FirebaseFirestore.instance
            .collection('planting_records')
            .where('userId', isEqualTo: user.uid)
            .get();
      }

      debugPrint('WAVE: Found ${snapshot.docs.length} records for user: ${user.uid}');

      // Sort locally to avoid "Missing Index" requirement in Firestore
      final docs = snapshot.docs;
      docs.sort((a, b) {
        final aDate = a.data()['datePlanted'] as Timestamp;
        final bDate = b.data()['datePlanted'] as Timestamp;
        return bDate.compareTo(aDate); // Descending
      });

      final List<Map<String, dynamic>> loadedTrees = [];
      int hCount = 0;
      int cCount = 0;

      for (var doc in docs) {
        final data = doc.data();
        final DateTime date = (data['datePlanted'] as Timestamp).toDate();
        final String formattedDate = DateFormat('dd MMM yyyy').format(date);
        
        final String rawStatus = data['healthStatus'] ?? 'Healthy';
        final bool isAlive = data['isAlive'] ?? true;
        
        String statusText;
        int statusColor;
        String category;
        String buttonText = 'View';
        bool isPrimary = false;

        if (!isAlive) {
          statusText = '○ Dead';
          statusColor = 0xFF9e9e9e;
          category = 'Care';
          cCount++;
        } else if (rawStatus == 'Healthy') {
          statusText = '✓ Healthy';
          statusColor = 0xFF10b981;
          category = 'Healthy';
          hCount++;
        } else if (rawStatus == 'Weak' || rawStatus == 'Diseased') {
          statusText = '⚠ Needs Attention';
          statusColor = 0xFFf59e0b;
          category = 'Care';
          buttonText = rawStatus == 'Diseased' ? 'Treat Now' : 'Fertilize';
          isPrimary = true;
          cCount++;
        } else {
          statusText = '○ Growing';
          statusColor = 0xFF64b5f6;
          category = 'Healthy';
          hCount++;
        }

        loadedTrees.add({
          'id': doc.id,
          'name': '${data['species'] ?? 'Tree'} #${doc.id.substring(0, 4).toUpperCase()}',
          'registeredDate': formattedDate,
          'status': statusText,
          'statusColor': statusColor,
          'buttonText': buttonText,
          'isPrimary': isPrimary,
          'category': category,
        });
      }

      trees.value = loadedTrees;
      totalCount.value = loadedTrees.length;
      healthyCount.value = hCount;
      careCount.value = cCount;

    } catch (e, stack) {
      debugPrint('WAVE_ERROR: Fail at loadTrees: $e');
      debugPrint('WAVE_STACK: $stack');
      Get.snackbar('Sync Error', 'Failed to bridge with Firebase cloud: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900]);
    } finally {
      isLoading.value = false;
    }
  }
  
  List<Map<String, dynamic>> get filteredTrees {
    if (selectedTab.value == 0) {
      return trees;
    } else if (selectedTab.value == 1) {
      return trees.where((tree) => tree['category'] == 'Healthy').toList();
    } else {
      return trees.where((tree) => tree['category'] == 'Care').toList();
    }
  }
}    


