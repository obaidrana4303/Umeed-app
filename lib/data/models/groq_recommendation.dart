/// Model for AI-generated planting recommendations from Groq LLM.

class RecommendedSpecies {
  final String name;
  final String localName;
  final String reason;
  final String careLevel; // 'Easy', 'Moderate', 'Hard'

  const RecommendedSpecies({
    required this.name,
    required this.localName,
    required this.reason,
    required this.careLevel,
  });

  factory RecommendedSpecies.fromJson(Map<String, dynamic> json) {
    return RecommendedSpecies(
      name: json['name'] as String? ?? '',
      localName: json['local_name'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      careLevel: json['care_level'] as String? ?? 'Moderate',
    );
  }
}

class GroqRecommendation {
  final String plantingStrategy;
  final String soilInsight;
  final String bestTimeToPlant;
  final List<RecommendedSpecies> species;

  const GroqRecommendation({
    required this.plantingStrategy,
    required this.soilInsight,
    required this.bestTimeToPlant,
    required this.species,
  });

  factory GroqRecommendation.fromJson(Map<String, dynamic> json) {
    final rawSpecies = (json['recommended_species'] as List<dynamic>?) ?? [];
    return GroqRecommendation(
      plantingStrategy: json['planting_strategy'] as String? ?? '',
      soilInsight: json['soil_insight'] as String? ?? '',
      bestTimeToPlant: json['best_time_to_plant'] as String? ?? '',
      species: rawSpecies
          .map((s) => RecommendedSpecies.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}
