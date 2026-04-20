import 'package:flutter/foundation.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';
import 'package:umeed_app/data/services/background_tree_sync_service.dart';
import 'package:umeed_app/data/services/co2_calculation_service.dart';

class DashboardState {
  final int totalTrees;
  final double totalCo2;
  final String lastSync;

  DashboardState({
    this.totalTrees = 0,
    this.totalCo2 = 0.0,
    this.lastSync = '',
  });

  DashboardState copyWith({
    int? totalTrees,
    double? totalCo2,
    String? lastSync,
  }) {
    return DashboardState(
      totalTrees: totalTrees ?? this.totalTrees,
      totalCo2: totalCo2 ?? this.totalCo2,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class AnalyticsState {
  final int totalTrees;
  final double totalCo2;
  final Map<String, dynamic> speciesBreakdown;
  final String summaryInsight;
  final String bestSpecies;
  final String plantingTip;
  final double monthlyGoal;
  final double currentProgress;

  AnalyticsState({
    this.totalTrees = 0,
    this.totalCo2 = 0.0,
    this.speciesBreakdown = const {},
    this.summaryInsight = 'Initializing...',
    this.bestSpecies = '...',
    this.plantingTip = '...',
    this.monthlyGoal = 0.0,
    this.currentProgress = 0.0,
  });

  AnalyticsState copyWith({
    int? totalTrees,
    double? totalCo2,
    Map<String, dynamic>? speciesBreakdown,
    String? summaryInsight,
    String? bestSpecies,
    String? plantingTip,
    double? monthlyGoal,
    double? currentProgress,
  }) {
    return AnalyticsState(
      totalTrees: totalTrees ?? this.totalTrees,
      totalCo2: totalCo2 ?? this.totalCo2,
      speciesBreakdown: speciesBreakdown ?? this.speciesBreakdown,
      summaryInsight: summaryInsight ?? this.summaryInsight,
      bestSpecies: bestSpecies ?? this.bestSpecies,
      plantingTip: plantingTip ?? this.plantingTip,
      monthlyGoal: monthlyGoal ?? this.monthlyGoal,
      currentProgress: currentProgress ?? this.currentProgress,
    );
  }
}

class DashboardSyncService {
  static final DashboardSyncService instance = DashboardSyncService._();
  DashboardSyncService._();

  final BackgroundTreeSyncService _treeSync = BackgroundTreeSyncService();
  final CO2CalculationService _co2Sync = CO2CalculationService();

  final ValueNotifier<DashboardState> homeState = ValueNotifier(DashboardState());
  final ValueNotifier<AnalyticsState> analyticsState = ValueNotifier(AnalyticsState());

  bool _isSyncing = false;

  /// Trigger 1: Tree Uploaded (Optimistic Update)
  Future<void> syncOnTreeUploaded(String userId, Map<String, dynamic> newTreeData) async {
    debugPrint('WAVE: Triggering sync on tree upload (Optimistic)...');
    
    // 1. Invalidate cache status
    await CacheManager.setCacheValid(false);

    // 2. Perform optimistic update via BackgroundTreeSyncService
    final result = await _treeSync.optimisticUpdate(userId, newTreeData);
    
    if (result != null) {
      // 3. Update UI instantly from optimistic results
      await _refreshUIFromCache();

      // 4. Fire background sync (non-blocking) for CO2 recalculation
      _runSyncPipeline(userId, trigger: 'upload');
    }
  }

  /// Trigger 2: User Login / App Launch
  Future<void> syncOnLogin(String userId) async {
    debugPrint('WAVE: Triggering sync on login for $userId...');
    
    // 1. Load cached data immediately
    await _refreshUIFromCache();

    // 2. Fire background sync in parallel
    _runSyncPipeline(userId, trigger: 'login');
  }

  /// Trigger 3: App Returns to Foreground
  Future<void> syncOnResume(String userId) async {
    final cache = await CacheManager.getAllCachedData();
    final lastSyncStr = cache['last_tree_sync'] as String?;
    
    if (lastSyncStr != null) {
      final lastSync = DateTime.parse(lastSyncStr);
      final minutesSinceLastSync = DateTime.now().difference(lastSync).inMinutes;

      if (minutesSinceLastSync > 30) {
        debugPrint('WAVE: Triggering sync on resume ($minutesSinceLastSync min since last sync)...');
        _runSyncPipeline(userId, trigger: 'resume');
      } else {
        debugPrint('WAVE: Skipping resume sync (only $minutesSinceLastSync min old).');
      }
    } else {
      _runSyncPipeline(userId, trigger: 'resume');
    }
  }

  /// Trigger 4: Manual Pull to Refresh
  Future<void> forceSync(String userId) async {
    debugPrint('WAVE: Manual force sync triggered...');
    await CacheManager.setCacheValid(false);
    await _runSyncPipeline(userId, trigger: 'force', forceGroq: true);
  }

  /// Internal Pipeline (Always Background)
  Future<void> _runSyncPipeline(String userId, {String trigger = 'unknown', bool forceGroq = false}) async {
    if (_isSyncing) {
      debugPrint('WAVE: Sync already in progress, skipping duplicate request.');
      return;
    }
    _isSyncing = true;

    try {
      // 1. Sync Trees from Firestore
      final speciesHash = await _treeSync.syncForestData(userId, trigger: trigger);

      if (speciesHash != null) {
        // 2. Sync CO2 Analytics via Groq (Smart Invalidation inside)
        final cache = await CacheManager.getAllCachedData();
        await _co2Sync.getCO2Analytics(
          speciesMap: Map<String, int>.from(cache['trees_by_species']),
          currentTreeCount: cache['total_tree_count'],
          currentSpeciesHash: speciesHash,
          forceRefresh: forceGroq,
        );
      }

      // 3. Silent UI Update
      await _refreshUIFromCache();
    } catch (e) {
      debugPrint('WAVE_ERROR: Sync pipeline failed: $e');
    } finally {
      _isSyncing = false;
    }
  }

  /// Refreshes the ValueNotifiers from the latest SharedPreferences data.
  Future<void> _refreshUIFromCache() async {
    final cache = await CacheManager.getAllCachedData();
    
    final totalTrees = cache['total_tree_count'] as int;
    final totalCo2 = cache['co2_total_kg'] as double;
    final goal = cache['monthly_goal_kg'] as double;
    
    // Calculate Monthly Progress (Annual CO2 / 12)
    final monthlySaved = totalCo2 / 12;
    final progress = goal > 0 ? (monthlySaved / goal).clamp(0.0, 1.0) : 0.0;

    homeState.value = homeState.value.copyWith(
      totalTrees: totalTrees,
      totalCo2: totalCo2,
      lastSync: cache['last_tree_sync'] ?? '',
    );

    analyticsState.value = analyticsState.value.copyWith(
      totalTrees: totalTrees,
      totalCo2: totalCo2,
      speciesBreakdown: cache['co2_by_species'],
      summaryInsight: cache['co2_summary'],
      bestSpecies: cache['co2_best_species'],
      plantingTip: cache['co2_planting_tip'],
      monthlyGoal: goal,
      currentProgress: progress,
    );

    debugPrint('WAVE: Dashboards notched with fresh cache data.');
  }
}
