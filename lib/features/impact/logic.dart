import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';
import 'package:umeed_app/data/models/app_models.dart';
import 'package:umeed_app/data/services/activity_logger_service.dart';
import 'package:umeed_app/data/services/background_tree_sync_service.dart';
import 'package:umeed_app/data/services/co2_calculation_service.dart';

class ImpactLogic extends GetxController {
  // Services
  final BackgroundTreeSyncService _syncService = BackgroundTreeSyncService();
  final CO2CalculationService _co2Service = CO2CalculationService();
  final ActivityLoggerService _logger = ActivityLoggerService.instance;

  // Observable Metrics
  var co2Saved = 0.0.obs;
  var totalTrees = 0.obs;
  var monthlyGoal = 0.0.obs;
  var bestSpecies = '...'.obs;
  var summaryInsight = '...'.obs;
  var plantingTip = '...'.obs;

  // State
  var isLoading = true.obs;
  var leaderboard = <LeaderboardModel>[].obs;
  var speciesBreakdown = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final userId = UserController.to.user?.uid;
    if (userId != null) {
      _logger.setUserId(userId);
      _logger.logActivity('leaderboard_viewed');
      loadImpactData(userId);
    }
  }

  double get monthlyCO2TargetProgress {
    if (monthlyGoal.value <= 0) return 0.0;
    // CO2 saved this month = Total annual CO2 / 12
    final monthlySaved = co2Saved.value / 12;
    return (monthlySaved / monthlyGoal.value).clamp(0.0, 1.0);
  }

  int get treesNeeded => monthlyGoal.value > 0
      ? ((monthlyGoal.value - (co2Saved.value / 12)) / 2.7).ceil()
      : 0;

  /// Main logic to fetch data using Cache-First approach.
  Future<void> loadImpactData(String userId) async {
    isLoading.value = true;

    // 1. Load from SharedPreferences instantly
    final cache = await CacheManager.getAllCachedData();
    _updateStateFromCache(cache);

    // 2. Refresh from Firestore in background
    String? speciesHash = await _syncService.syncForestData(userId);

    if (speciesHash != null) {
      // 3. Recalculate CO2 if needed (Smart Cache Invalidation happens inside)
      final treesBySpeciesRaw = await CacheManager.getAllCachedData();
      final Map<String, int> speciesMap = Map<String, int>.from(treesBySpeciesRaw['trees_by_species']);
      
      final co2Data = await _co2Service.getCO2Analytics(
        speciesMap: speciesMap,
        currentTreeCount: treesBySpeciesRaw['total_tree_count'] as int,
        currentSpeciesHash: speciesHash,
        forceRefresh: false,
      );

      _updateStateFromCO2(co2Data);
    }

    // 4. Load Monthly Goal from Firestore if cache is stale/empty
    await _fetchActiveGoal(userId);

    // 5. Load Leaderboard (Prompt says DO NOT MODIFY, keeping static/dummy but reactive)
    leaderboard.value = _getDummyLeaderboard();

    isLoading.value = false;
  }

  void _updateStateFromCache(Map<String, dynamic> cache) {
    totalTrees.value = cache['total_tree_count'] as int;
    co2Saved.value = cache['co2_total_kg'] as double;
    summaryInsight.value = cache['co2_summary'] as String? ?? 'Calculating insights...';
    bestSpecies.value = cache['co2_best_species'] as String? ?? '...';
    plantingTip.value = cache['co2_planting_tip'] as String? ?? 'Check back soon.';
    monthlyGoal.value = cache['monthly_goal_kg'] as double;
    speciesBreakdown.value = cache['co2_by_species'] as Map<String, dynamic>;
  }

  void _updateStateFromCO2(Map<String, dynamic> data) {
    co2Saved.value = data['total_co2_kg_per_year'] as double;
    summaryInsight.value = data['summary'] as String? ?? '';
    bestSpecies.value = data['best_species'] as String? ?? '';
    plantingTip.value = data['planting_tip'] as String? ?? '';
    speciesBreakdown.value = data['by_species'] as Map<String, dynamic>;
  }

  Future<void> _fetchActiveGoal(String userId) async {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    
    // Check if cache month matches
    final cachedData = await CacheManager.getAllCachedData();
    if (cachedData['monthly_goal_month'] == currentMonth) {
      monthlyGoal.value = cachedData['monthly_goal_kg'] as double;
      return;
    }

    // Otherwise fetch from Firestore
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(currentMonth)
          .get();
      
      if (doc.exists) {
        final goalValue = (doc.data()?['monthlyco2GoalKg'] ?? 0.0).toDouble();
        monthlyGoal.value = goalValue;
        await CacheManager.saveMonthlyGoal(goalValue, currentMonth);
      }
    } catch (e) {
      debugPrint('WAVE_ERROR: Goal fetch failed: $e');
    }
  }

  Future<void> updateMonthlyGoal(double value) async {
    final userId = UserController.to.user?.uid;
    if (userId == null) return;

    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    monthlyGoal.value = value;

    try {
      // Write to Firestore and Cache
      await Future.wait([
        FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('goals')
            .doc(currentMonth)
            .set({
          'monthlyco2GoalKg': value,
          'setAt': FieldValue.serverTimestamp(),
          'month': currentMonth,
        }),
        CacheManager.saveMonthlyGoal(value, currentMonth),
      ]);
    } catch (e) {
      debugPrint('WAVE_ERROR: Goal save failed: $e');
    }
  }

  /// Real-time stream of the last 10 activities for this user.
  Stream<List<Map<String, dynamic>>> get activityStream {
    final userId = UserController.to.user?.uid;
    if (userId == null) return Stream.value([]);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => doc.data()).toList();
      // Cache the activities for instant load on next open
      CacheManager.cacheActivities(docs);
      return docs;
    });
  }

  List<LeaderboardModel> _getDummyLeaderboard() {
    return [
      LeaderboardModel(rank: '1', name: 'Green Warriors', trees: 1247, isCurrentUser: false),
      LeaderboardModel(rank: '2', name: 'EcoFriends', trees: 891, isCurrentUser: false),
      LeaderboardModel(rank: '3', name: 'You', trees: totalTrees.value, isCurrentUser: true),
    ];
  }
}


