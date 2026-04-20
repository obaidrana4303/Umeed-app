import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheManager {
  static const String keyTotalTreeCount = 'total_tree_count';
  static const String keyTreesBySpecies = 'trees_by_species';
  static const String keyLastTreeSync = 'last_tree_sync';
  static const String keySpeciesHash = 'species_hash';
  static const String keyCacheValid = 'cache_valid';
  static const String keyLastSyncTrigger = 'last_sync_trigger';

  static const String keyCO2TotalKg = 'co2_total_kg';
  static const String keyCO2BySpecies = 'co2_by_species';
  static const String keyCO2Summary = 'co2_summary';
  static const String keyCO2BestSpecies = 'co2_best_species';
  static const String keyCO2PlantingTip = 'co2_planting_tip';
  static const String keyCO2LastUpdated = 'co2_last_updated';
  static const String keyGroqLastTreeCount = 'groq_last_tree_count';
  static const String keyGroqSpeciesHash = 'groq_species_hash';

  static const String keyMonthlyGoalKg = 'monthly_goal_kg';
  static const String keyMonthlyGoalMonth = 'monthly_goal_month';
  static const String keyRecentActivitiesCache = 'recent_activities_cache';

  /// Batches multiple tree-related sync results into SharedPreferences.
  static Future<void> saveTreeSyncResults({
    required int totalCount,
    required Map<String, int> speciesMap,
    required String lastSync,
    required String speciesHash,
    String? trigger,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setInt(keyTotalTreeCount, totalCount),
      prefs.setString(keyTreesBySpecies, jsonEncode(speciesMap)),
      prefs.setString(keyLastTreeSync, lastSync),
      prefs.setString(keySpeciesHash, speciesHash),
      prefs.setBool(keyCacheValid, true),
      if (trigger != null) prefs.setString(keyLastSyncTrigger, trigger),
    ]);
  }

  /// Batches all CO2 analytics results from Groq.
  static Future<void> saveCO2Analytics({
    required double totalCO2,
    required String bySpeciesJson,
    required String summary,
    required String bestSpecies,
    required String plantingTip,
    required int lastTreeCount,
    required String speciesHash,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    await Future.wait([
      prefs.setDouble(keyCO2TotalKg, totalCO2),
      prefs.setString(keyCO2BySpecies, bySpeciesJson),
      prefs.setString(keyCO2Summary, summary),
      prefs.setString(keyCO2BestSpecies, bestSpecies),
      prefs.setString(keyCO2PlantingTip, plantingTip),
      prefs.setString(keyCO2LastUpdated, now),
      prefs.setInt(keyGroqLastTreeCount, lastTreeCount),
      prefs.setString(keyGroqSpeciesHash, speciesHash),
    ]);
  }

  /// Saves the monthly goal data.
  static Future<void> saveMonthlyGoal(double goal, String month) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setDouble(keyMonthlyGoalKg, goal),
      prefs.setString(keyMonthlyGoalMonth, month),
    ]);
  }

  /// Sets the cache valid status.
  static Future<void> setCacheValid(bool isValid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyCacheValid, isValid);
  }

  /// Getters for instant UI loading
  static Future<Map<String, dynamic>> getAllCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'total_tree_count': prefs.getInt(keyTotalTreeCount) ?? 0,
      'trees_by_species': jsonDecode(prefs.getString(keyTreesBySpecies) ?? '{}'),
      'last_tree_sync': prefs.getString(keyLastTreeSync),
      'species_hash': prefs.getString(keySpeciesHash),
      'cache_valid': prefs.getBool(keyCacheValid) ?? false,
      'last_sync_trigger': prefs.getString(keyLastSyncTrigger) ?? 'none',
      'co2_total_kg': prefs.getDouble(keyCO2TotalKg) ?? 0.0,
      'co2_by_species': jsonDecode(prefs.getString(keyCO2BySpecies) ?? '{}'),
      'co2_summary': prefs.getString(keyCO2Summary) ?? '',
      'co2_best_species': prefs.getString(keyCO2BestSpecies) ?? '',
      'co2_planting_tip': prefs.getString(keyCO2PlantingTip) ?? '',
      'co2_last_updated': prefs.getString(keyCO2LastUpdated),
      'groq_last_tree_count': prefs.getInt(keyGroqLastTreeCount) ?? 0,
      'groq_species_hash': prefs.getString(keyGroqSpeciesHash) ?? '',
      'monthly_goal_kg': prefs.getDouble(keyMonthlyGoalKg) ?? 0.0,
      'monthly_goal_month': prefs.getString(keyMonthlyGoalMonth) ?? '',
      'activities': jsonDecode(prefs.getString(keyRecentActivitiesCache) ?? '[]'),
    };
  }

  static Future<void> cacheActivities(List<Map<String, dynamic>> activities) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Process activities to convert Timestamps to ISO strings for JSON storage
    final serializableActivities = activities.map((activity) {
      final processed = Map<String, dynamic>.from(activity);
      if (processed['timestamp'] is Timestamp) {
        processed['timestamp'] = (processed['timestamp'] as Timestamp).toDate().toIso8601String();
      }
      return processed;
    }).toList();

    await prefs.setString(keyRecentActivitiesCache, jsonEncode(serializableActivities));
    debugPrint('WAVE: Cached ${activities.length} activities locally.');
  }
}
