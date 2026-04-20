import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';
import 'package:umeed_app/data/services/groq_service.dart';

class CO2CalculationService {
  final GroqService _groqService = GroqService();

  /// Calculates or retrieves CO2 analytics based on cache validity.
  Future<Map<String, dynamic>> getCO2Analytics({
    required Map<String, int> speciesMap,
    required int currentTreeCount,
    required String currentSpeciesHash,
    bool forceRefresh = false,
  }) async {
    final cachedData = await CacheManager.getAllCachedData();
    
    // 1. Check Smart Cache Invalidation logic
    final lastUpdatedStr = cachedData['co2_last_updated'] as String?;
    final lastTreeCount = cachedData['groq_last_tree_count'] as int;
    final lastSpeciesHash = cachedData['groq_species_hash'] as String;

    bool shouldCallGroq = true;

    if (lastUpdatedStr != null) {
      final lastUpdated = DateTime.parse(lastUpdatedStr);
      final hoursSinceLastCall = DateTime.now().difference(lastUpdated).inHours;

      // Only call Groq if:
      // - More than 6 hours have passed
      // - Tree count has changed
      // - Species composition (hash) has changed
      // - User forced refresh
      shouldCallGroq = hoursSinceLastCall > 6 ||
          currentTreeCount != lastTreeCount ||
          currentSpeciesHash != lastSpeciesHash ||
          forceRefresh;
      
      if (!shouldCallGroq) {
        debugPrint('WAVE: Serving CO2 data from cache (Last updated ${hoursSinceLastCall}h ago)');
        return {
          'total_co2_kg_per_year': cachedData['co2_total_kg'],
          'by_species': cachedData['co2_by_species'],
          'summary': cachedData['co2_summary'],
          'best_species': cachedData['co2_best_species'],
          'planting_tip': cachedData['co2_planting_tip'],
        };
      }
    }

    // 2. Multi-step validation: Do NOT trigger if map is empty
    if (speciesMap.isEmpty) {
      return {
        'total_co2_kg_per_year': 0.0,
        'by_species': {},
        'summary': 'Plant some trees to see your CO2 impact!',
        'best_species': 'None',
        'planting_tip': 'Registration of local species helps in accurate analysis.',
      };
    }

    // 3. Call Groq ONCE (batched)
    final result = await _groqService.getCO2Analytics(speciesMap: speciesMap);

    return result.fold(
      (error) {
        debugPrint('WAVE_ERROR: Groq CO2 calculation failed: $error');
        // Fallback to cache if available, even if stale, to prevent UI break
        return {
          'total_co2_kg_per_year': cachedData['co2_total_kg'] ?? 0.0,
          'by_species': cachedData['co2_by_species'] ?? {},
          'summary': cachedData['co2_summary'] ?? 'Error updating metrics. Please check connection.',
          'best_species': cachedData['co2_best_species'] ?? 'N/A',
          'planting_tip': cachedData['co2_planting_tip'] ?? 'Retry later.',
          'error': error,
        };
      },
      (data) async {
        // 4. Store all results in ONE batched write
        await CacheManager.saveCO2Analytics(
          totalCO2: (data['total_co2_kg_per_year'] as num).toDouble(),
          bySpeciesJson: jsonEncode(data['by_species']),
          summary: data['summary'] as String? ?? '',
          bestSpecies: data['best_species'] as String? ?? '',
          plantingTip: data['planting_tip'] as String? ?? '',
          lastTreeCount: currentTreeCount,
          speciesHash: currentSpeciesHash,
        );
        return data;
      },
    );
  }
}
