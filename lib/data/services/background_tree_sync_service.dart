import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';

class BackgroundTreeSyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Syncs the user's forest data in the background.
  /// Returns the species hash for further CO2 calculation checks.
  Future<String?> syncForestData(String userId, {String trigger = 'unknown'}) async {
    try {
      debugPrint('WAVE: Starting background tree sync ($trigger) for $userId...');

      // 1. Single snapshot read from global planting_records
      final snapshot = await _firestore
          .collection('planting_records')
          .where('userId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isEmpty) {
        debugPrint('WAVE: No trees found for user: $userId');
        await CacheManager.saveTreeSyncResults(
          totalCount: 0,
          speciesMap: {},
          lastSync: DateTime.now().toIso8601String(),
          speciesHash: '',
          trigger: trigger,
        );
        return '';
      }

      // 2. Count total and group by species
      int totalCount = snapshot.docs.length;
      Map<String, int> speciesMap = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final species = data['species'] as String? ?? 'Unknown';
        speciesMap[species] = (speciesMap[species] ?? 0) + 1;
      }

      // 3. Generate species hash (fingerprint)
      final speciesHash = _generateHash(speciesMap);

      debugPrint('WAVE: Sync complete. Total: $totalCount, Hash: $speciesHash');

      // 4. Batch write to SharedPreferences
      await CacheManager.saveTreeSyncResults(
        totalCount: totalCount,
        speciesMap: speciesMap,
        lastSync: DateTime.now().toIso8601String(),
        speciesHash: speciesHash,
        trigger: trigger,
      );

      return speciesHash;
    } catch (e) {
      debugPrint('WAVE_ERROR: Sync failed: $e');
      return null;
    }
  }

  /// Optimistically updates the local cache with a new tree to jumpstart UI.
  Future<Map<String, dynamic>?> optimisticUpdate(String userId, Map<String, dynamic> newTree) async {
    try {
      debugPrint('WAVE: Performing optimistic local update for new $userId tree...');
      
      // Load current cache
      final cache = await CacheManager.getAllCachedData();
      int totalCount = cache['total_tree_count'] as int;
      Map<String, int> speciesMap = Map<String, int>.from(cache['trees_by_species']);

      // 1. Add new tree to local count
      totalCount++;
      final species = newTree['species'] as String? ?? 'Unknown';
      speciesMap[species] = (speciesMap[species] ?? 0) + 1;

      // 2. Generate new hash
      final speciesHash = _generateHash(speciesMap);

      // 3. Save to SharedPreferences instantly
      await CacheManager.saveTreeSyncResults(
        totalCount: totalCount,
        speciesMap: speciesMap,
        lastSync: DateTime.now().toIso8601String(),
        speciesHash: speciesHash,
        trigger: 'upload_optimistic',
      );

      return {
        'totalCount': totalCount,
        'speciesMap': speciesMap,
        'speciesHash': speciesHash,
      };
    } catch (e) {
      debugPrint('WAVE_ERROR: Optimistic update failed: $e');
      return null;
    }
  }

  /// Private helper for MD5 hash generation of species composición.
  String _generateHash(Map<String, int> speciesMap) {
    if (speciesMap.isEmpty) return '';
    // Sort keys to ensure consistent hash for same composition
    final sortedKeys = speciesMap.keys.toList()..sort();
    final sortedMap = {for (var k in sortedKeys) k: speciesMap[k]};
    final jsonString = jsonEncode(sortedMap);
    return md5.convert(utf8.encode(jsonString)).toString();
  }
}
