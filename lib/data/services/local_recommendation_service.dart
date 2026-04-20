import 'dart:math';
import '../models/tree_cover_model.dart';

class LocalRecommendationService {
  /// Calculates the center lat/lon from a polygon's coordinates (centroid)
  static RecommendationCenter calculateCentroid(GridGeometry geometry) {
    if (geometry.coordinates.isEmpty || geometry.coordinates.first.isEmpty) {
      return const RecommendationCenter(lat: 0.0, lon: 0.0);
    }

    final ring = geometry.coordinates.first;
    double sumLon = 0;
    double sumLat = 0;
    int count = 0;

    for (final point in ring) {
      if (point.length >= 2) {
        sumLon += (point[0] as num).toDouble(); // longitude
        sumLat += (point[1] as num).toDouble(); // latitude
        count++;
      }
    }

    if (count == 0) return const RecommendationCenter(lat: 0.0, lon: 0.0);

    return RecommendationCenter(
      lat: sumLat / count,
      lon: sumLon / count,
    );
  }

  /// Takes the full grid analysis and returns top 4 recommendations
  /// with real lat/lon calculated from their geometry
  static List<PlantingRecommendation> getTopRecommendations(
    GridAnalysis gridAnalysis, {
    int topN = 4,
    double? centerLat,   // User's selected lat
    double? centerLon,   // User's selected lon
    double? radiusKm,    // Selected radius in km
  }) {
    // Filter features
    var validFeatures = gridAnalysis.features.where((feature) {
      return feature.geometry.coordinates.isNotEmpty &&
             feature.geometry.coordinates.first.isNotEmpty;
    }).toList();

    // Filter to only cells within the analysis radius if provided
    if (centerLat != null && centerLon != null && radiusKm != null) {
      validFeatures = validFeatures.where((feature) {
        final center = calculateCentroid(feature.geometry);
        final distance = _distanceKm(
          centerLat, centerLon,
          center.lat, center.lon,
        );
        // Add a small buffer (e.g. 10%) to account for tile edges
        return distance <= (radiusKm * 1.1); 
      }).toList();
    }

    // Sort by suitability score descending
    validFeatures.sort((a, b) => b.properties.suitabilityScore
        .compareTo(a.properties.suitabilityScore));

    // Take top N
    final topFeatures = validFeatures.take(topN).toList();

    // Convert to PlantingRecommendation with real center
    return topFeatures.asMap().entries.map((entry) {
      final rank = entry.key + 1;
      final feature = entry.value;
      final props = feature.properties;
      final center = calculateCentroid(feature.geometry);

      return PlantingRecommendation(
        id: feature.id,
        rank: rank,
        suitabilityScore: props.suitabilityScore,
        treePercentage: props.treePercentage,
        builtUpPercentage: props.builtUpPercentage,
        scoreBreakdown: props.suitability,
        reasons: _generateReasons(props),
        center: center, // Accurate coordinates from geometry
        description: props.description,
        zone: props.zone,
        priority: props.priority,
        color: props.color,
      );
    }).toList();
  }

  /// Auto-generates reasons based on cell properties for better insights
  static List<String> _generateReasons(GridProperties props) {
    final List<String> reasons = [];

    if (props.treePercentage < 5) {
      reasons.add('Very low tree cover — high planting priority');
    } else if (props.treePercentage < 20) {
      reasons.add('Low tree cover — good planting opportunity');
    }

    if (props.grassPercentage > 20) {
      reasons.add('Grassland present — easy to plant');
    }

    if (props.croplandPercentage > 20) {
      reasons.add('Cropland area — suitable for agroforestry');
    }

    if (props.barePercentage > 20) {
      reasons.add('Bare land — ideal for new plantation');
    }

    if (props.builtUpPercentage < 10) {
      reasons.add('Low urban density — accessible for planting');
    }

    if (props.suitabilityScore >= 70) {
      reasons.add('Excellent soil and land conditions');
    } else if (props.suitabilityScore >= 40) {
      reasons.add('Good planting potential');
    }

    if (reasons.isEmpty) {
      reasons.add('Suitable area for tree planting');
    }

    return reasons;
  }

  /// Haversine distance formula
  static double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0; // Earth's radius in km
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) *
            cos(_toRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _toRad(double deg) => deg * pi / 180;
}
