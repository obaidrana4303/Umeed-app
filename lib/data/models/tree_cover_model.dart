enum AnalysisRadius {
  halfKm(500, '0.5 km'),
  oneKm(1000, '1 km'),
  twoKm(2000, '2 km');

  final int meters;
  final String label;

  const AnalysisRadius(this.meters, this.label);

  double get km => meters / 1000.0;
}

class GridGeometry {
  final String type;
  final List<List<List<double>>> coordinates; // [[[lon, lat], ...]]

  const GridGeometry({
    required this.type,
    required this.coordinates,
  });

  factory GridGeometry.fromJson(Map<String, dynamic> json) {
    var rawCoords = (json['coordinates'] as List?) ?? [];
    List<List<List<double>>> coords = rawCoords.map((ring) {
      return (ring as List).map((pt) {
        return [(pt[0] as num?)?.toDouble() ?? 0.0, (pt[1] as num?)?.toDouble() ?? 0.0];
      }).toList();
    }).toList();

    return GridGeometry(
      type: (json['type'] as String?) ?? 'Polygon',
      coordinates: coords,
    );
  }
}

class RecommendationCenter {
  final double lat;
  final double lon;

  const RecommendationCenter({required this.lat, required this.lon});

  factory RecommendationCenter.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RecommendationCenter(lat: 0.0, lon: 0.0);
    
    // Robustly parse latitude and longitude from various possible keys
    final double lat = _parseNum(json['lat'] ?? json['latitude'] ?? json['Latitude'] ?? json['Lat'] ?? 0.0);
    final double lon = _parseNum(json['lon'] ?? json['longitude'] ?? json['Longitude'] ?? json['Lon'] ?? json['lng'] ?? json['Long'] ?? 0.0);
    
    return RecommendationCenter(lat: lat, lon: lon);
  }

  static double _parseNum(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }
}

class ScoreBreakdown {
  final double landScore;
  final double soilScore;
  final double climateScore;
  final double terrainScore;

  const ScoreBreakdown({
    required this.landScore,
    required this.soilScore,
    this.climateScore = 0.0,
    this.terrainScore = 0.0,
  });

  factory ScoreBreakdown.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ScoreBreakdown(landScore: 0.0, soilScore: 0.0);
    return ScoreBreakdown(
      landScore: (json['land_score'] as num?)?.toDouble() ?? 0.0,
      soilScore: (json['soil_score'] as num?)?.toDouble() ?? 0.0,
      climateScore: (json['climate_score'] as num?)?.toDouble() ?? 0.0,
      terrainScore: (json['terrain_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GridProperties {
  final int id;
  final double treePercentage;
  final double builtUpPercentage;
  final double shrubPercentage;
  final double grassPercentage;
  final double croplandPercentage;
  final double barePercentage;
  final double waterPercentage;
  final String zone;
  final String priority;
  final String color;
  final String description;
  final List<String> reasons;
  final RecommendationCenter center;
  final double suitabilityScore;
  final ScoreBreakdown suitability;

  const GridProperties({
    required this.id,
    required this.treePercentage,
    required this.builtUpPercentage,
    required this.shrubPercentage,
    required this.grassPercentage,
    required this.croplandPercentage,
    required this.barePercentage,
    required this.waterPercentage,
    required this.zone,
    required this.priority,
    required this.color,
    required this.description,
    required this.reasons,
    required this.center,
    required this.suitabilityScore,
    required this.suitability,
  });

  String get predominantClass {
    final Map<String, double> classes = {
      'Trees': treePercentage,
      'Shrubs': shrubPercentage,
      'Grassland': grassPercentage,
      'Cropland': croplandPercentage,
      'Built-up': builtUpPercentage,
      'Bare': barePercentage,
      'Water': waterPercentage,
    };
    var maxEntry = classes.entries.first;
    for (var entry in classes.entries) {
      if (entry.value > maxEntry.value) maxEntry = entry;
    }
    return maxEntry.key;
  }

  factory GridProperties.fromJson(Map<String, dynamic> json, [int? featureId]) {
    final suitabilityData = (json['suitability'] as Map<String, dynamic>?) ?? {};
    return GridProperties(
      id: featureId ?? -1,
      treePercentage: (json['tree_percentage'] as num?)?.toDouble() ?? 0.0,
      builtUpPercentage: (json['builtup_percentage'] as num?)?.toDouble() ?? 0.0,
      shrubPercentage: (json['shrub_percentage'] as num?)?.toDouble() ?? 0.0,
      grassPercentage: (json['grass_percentage'] as num?)?.toDouble() ?? 0.0,
      croplandPercentage: (json['cropland_percentage'] as num?)?.toDouble() ?? 0.0,
      barePercentage: (json['bare_percentage'] as num?)?.toDouble() ?? 0.0,
      waterPercentage: (json['water_percentage'] as num?)?.toDouble() ?? 0.0,
      zone: (json['zone'] as String?) ?? 'Unknown',
      priority: (json['priority'] as String?) ?? 'LOW',
      color: (json['color'] as String?) ?? '#FFFFFF',
      description: (json['description'] as String?) ?? '',
      reasons: (json['reasons'] as List<dynamic>?)?.cast<String>() ?? [],
      center: RecommendationCenter.fromJson(json['center'] as Map<String, dynamic>?),
      suitabilityScore: (suitabilityData['total_score'] as num?)?.toDouble() ?? 0.0,
      suitability: ScoreBreakdown.fromJson(suitabilityData),
    );
  }
}

class GridFeature {
  final String type;
  final int id;
  final GridProperties properties;
  final GridGeometry geometry;

  const GridFeature({
    required this.type,
    required this.id,
    required this.properties,
    required this.geometry,
  });

  factory GridFeature.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt() ?? -1;
    return GridFeature(
      type: (json['type'] as String?) ?? 'Feature',
      id: id,
      properties: GridProperties.fromJson(
          (json['properties'] as Map<String, dynamic>?) ?? {}, id),
      geometry:
          GridGeometry.fromJson((json['geometry'] as Map<String, dynamic>?) ?? {}),
    );
  }
}

class GridAnalysis {
  final String type;
  final List<GridFeature> features;

  const GridAnalysis({
    required this.type,
    required this.features,
  });

  factory GridAnalysis.fromJson(Map<String, dynamic> json) {
    var fList = (json['features'] as List?) ?? [];
    List<GridFeature> features = fList
        .map((i) => GridFeature.fromJson(i as Map<String, dynamic>))
        .toList();

    return GridAnalysis(
      type: (json['type'] as String?) ?? 'FeatureCollection',
      features: features,
    );
  }
}

class ZoneSummary {
  final int highlySuitableCount;
  final int moderatelySuitableCount;
  final int unsuitableCount;

  const ZoneSummary({
    required this.highlySuitableCount,
    required this.moderatelySuitableCount,
    required this.unsuitableCount,
  });

  factory ZoneSummary.fromJson(Map<String, dynamic> json) {
    return ZoneSummary(
      highlySuitableCount: (json['A'] as num?)?.toInt() ?? 0,
      moderatelySuitableCount: (json['B'] as num?)?.toInt() ?? 0,
      unsuitableCount: (json['C'] as num?)?.toInt() ?? 0,
    );
  }
}

class OverallMetrics {
  final double treePercentage;
  final double builtUpPercentage;
  final double croplandPercentage;

  const OverallMetrics({
    required this.treePercentage,
    required this.builtUpPercentage,
    required this.croplandPercentage,
  });

  factory OverallMetrics.fromJson(Map<String, dynamic> json) {
    return OverallMetrics(
      treePercentage: (json['tree_percentage'] as num?)?.toDouble() ?? 0.0,
      builtUpPercentage: (json['builtup_percentage'] as num?)?.toDouble() ?? 0.0,
      croplandPercentage: (json['cropland_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class TreeCoverLocation {
  final double lat;
  final double lon;
  final double radiusKm;

  const TreeCoverLocation({
    required this.lat,
    required this.lon,
    required this.radiusKm,
  });

  factory TreeCoverLocation.fromJson(Map<String, dynamic> json) {
    return TreeCoverLocation(
      lat: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      lon: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusKm: (json['radius_km'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PlantingRecommendation {
  final int id;
  final int rank;
  final double suitabilityScore;
  final double treePercentage;
  final double builtUpPercentage;
  final ScoreBreakdown scoreBreakdown;
  final List<String> reasons;
  final RecommendationCenter center;
  final String description;
  final String zone;
  final String priority;
  final String color;

  const PlantingRecommendation({
    required this.id,
    required this.rank,
    required this.suitabilityScore,
    required this.treePercentage,
    this.builtUpPercentage = 0.0,
    required this.scoreBreakdown,
    required this.reasons,
    required this.center,
    required this.description,
    required this.zone,
    this.priority = 'LOW',
    this.color = '#16a34a',
  });

  factory PlantingRecommendation.fromJson(Map<String, dynamic> json, int rank, {RecommendationCenter? fallbackCenter}) {
    final Map<String, dynamic> suitabilityData = (json['suitability'] as Map<String, dynamic>?) ?? {};
    
    // Explicit type extraction to prevent compiler confusion
    final dynamic rawScore = suitabilityData['total_score'] ?? suitabilityData['score'] ?? json['suitability_score'];
    final double suitabilityScore = (rawScore is num) ? rawScore.toDouble() : 0.0;
    
    final dynamic rawReasons = json['reasons'] ?? json['recommendation_reasons'];
    final List<String> reasons = (rawReasons is List) 
        ? rawReasons.map((e) => e.toString()).toList() 
        : <String>[];

    final Map<String, dynamic> rawCenter = (json['center'] as Map<String, dynamic>?) ?? 
                                         (json['location'] as Map<String, dynamic>?) ?? 
                                         json; // Fallback to top-level latitude/longitude

    var center = RecommendationCenter.fromJson(rawCenter);
    if (center.lat == 0.0 && center.lon == 0.0 && fallbackCenter != null) {
      center = fallbackCenter;
    }

    return PlantingRecommendation(
      id: (json['id'] as num?)?.toInt() ?? -1,
      rank: rank,
      suitabilityScore: suitabilityScore,
      treePercentage: (json['tree_percentage'] as num?)?.toDouble() ?? 0.0,
      builtUpPercentage: (json['builtup_percentage'] as num?)?.toDouble() ?? 0.0,
      scoreBreakdown: ScoreBreakdown.fromJson(suitabilityData),
      reasons: reasons,
      center: center,
      description: (json['description'] as String?) ?? '',
      zone: (json['zone'] as String?) ?? 'C',
      priority: (json['priority'] as String?) ?? 'LOW',
      color: (json['color'] as String?) ?? '#16a34a',
    );
  }
}

class TreeCoverResponse {
  final String status;
  final TreeCoverLocation location;
  final OverallMetrics overallMetrics;
  final ZoneSummary zoneSummary;
  final GridAnalysis gridAnalysis;
  final List<PlantingRecommendation> topRecommendations;

  const TreeCoverResponse({
    required this.status,
    required this.location,
    required this.overallMetrics,
    required this.zoneSummary,
    required this.gridAnalysis,
    this.topRecommendations = const [],
  });

  factory TreeCoverResponse.fromJson(Map<String, dynamic> json) {
    final rawRecs = (json['top_recommendations'] as List<dynamic>?) ?? [];
    final loc = TreeCoverLocation.fromJson(
          (json['location'] as Map<String, dynamic>?) ?? {});
          
    return TreeCoverResponse(
      status: (json['status'] as String?) ?? 'success',
      location: loc,
      overallMetrics: OverallMetrics.fromJson(
          (json['overall_metrics'] as Map<String, dynamic>?) ?? {}),
      zoneSummary: ZoneSummary.fromJson(
          (json['zone_summary'] as Map<String, dynamic>?) ?? {}),
      gridAnalysis: GridAnalysis.fromJson(
          (json['grid_analysis'] as Map<String, dynamic>?) ?? {}),
      topRecommendations: rawRecs
          .asMap()
          .entries
          .map((e) {
            final map = (e.value as Map<String, dynamic>?) ?? {};
            final fallback = RecommendationCenter(lat: loc.lat, lon: loc.lon);
            return PlantingRecommendation.fromJson(map, e.key + 1, fallbackCenter: fallback);
          })
          .toList(),
    );
  }
}
