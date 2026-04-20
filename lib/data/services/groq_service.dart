import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import '../models/groq_recommendation.dart';
import 'secrets.dart';

class GroqService {
  static const String _apiUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _apiKey = Secrets.groqApiKey;
  static const String _model = 'llama-3.3-70b-versatile';

  /// Calls Groq LLM with real soil/climate context and returns structured
  /// planting recommendations for the given location.
  Future<Either<String, GroqRecommendation>> getPlantingRecommendations({
    required double latitude,
    required double longitude,
    required double treeCoverPct,
    required double builtUpPct,
    required double croplandPct,
  }) async {
    const systemPrompt = '''
You are an expert botanist and environmental scientist specializing in Pakistan's 
ecosystems. Given environmental data for a location, you return precise, 
structured JSON with planting recommendations. Your response MUST be valid JSON 
only — no explanations, no markdown, no extra text.

Return this exact JSON structure:
{
  "planting_strategy": "2-3 sentence strategy for this specific area",
  "soil_insight": "1-2 sentence insight about the soil/land conditions",
  "best_time_to_plant": "Best season or months for planting here",
  "recommended_species": [
    {
      "name": "Scientific or common name",
      "local_name": "Urdu/Punjabi local name",
      "reason": "Why this species suits this location",
      "care_level": "Easy"
    }
  ]
}

Provide 3-5 species. care_level MUST be one of: "Easy", "Moderate", "Hard".
''';

    final userPrompt = '''
Location: Lat ${latitude.toStringAsFixed(4)}, Lon ${longitude.toStringAsFixed(4)} (Pakistan)
Tree cover: ${treeCoverPct.toStringAsFixed(1)}%
Built-up area: ${builtUpPct.toStringAsFixed(1)}%
Cropland: ${croplandPct.toStringAsFixed(1)}%

Provide planting recommendations for this area.
''';

    try {
      debugPrint(
          'GroqService: Requesting recommendations for Lat ${latitude.toStringAsFixed(2)}, Lon ${longitude.toStringAsFixed(2)} using $_model');

      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.7,
              'max_tokens': 2048,
              'top_p': 1,
              'stream': false,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(const Duration(seconds: 45));

      debugPrint('GroqService: Response status ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final content =
            decoded['choices']?[0]?['message']?['content'] as String?;

        if (content == null || content.isEmpty) {
          return const Left('Groq Error: Empty response from AI');
        }

        debugPrint('GroqService: Raw Content: $content');

        try {
          final json = jsonDecode(content) as Map<String, dynamic>;
          debugPrint('GroqService: Successfully parsed JSON');
          return Right(GroqRecommendation.fromJson(json));
        } catch (e) {
          debugPrint('GroqService: JSON Parsing Error: $e');
          // If strictly not JSON, try stripping markdown if any
          if (content.contains('```')) {
            final first = content.indexOf('{');
            final last = content.lastIndexOf('}');
            if (first != -1 && last != -1) {
              final stripped = content.substring(first, last + 1);
              final json = jsonDecode(stripped) as Map<String, dynamic>;
              return Right(GroqRecommendation.fromJson(json));
            }
          }
          return Left('Groq Error: Failed to parse AI response - $e');
        }
      } else {
        String errorMsg = 'Groq API Error: status ${response.statusCode}';
        try {
          final errorDecoded = jsonDecode(response.body);
          final serverMsg = errorDecoded['error']?['message'] as String?;
          if (serverMsg != null) {
            errorMsg = serverMsg;
          }
        } catch (_) {
          errorMsg = '$errorMsg - ${response.reasonPhrase}';
        }
        debugPrint(errorMsg);
        return Left(errorMsg);
      }
    } catch (e) {
      final error = 'Groq Exception: ${e.toString()}';
      debugPrint(error);
      return Left(error);
    }
  }

  /// Expert environmental scientist prompt to calculate CO2 sequestration for trees in Pakistan.
  Future<Either<String, Map<String, dynamic>>> getCO2Analytics({
    required Map<String, int> speciesMap,
  }) async {
    const systemPrompt = '''
You are an expert environmental scientist specializing in Pakistan's tree species and 
carbon sequestration. Given a map of species and counts, you return precise, 
structured JSON with CO2 absorption data. Your response MUST be valid JSON 
only — no explanations, no markdown, no extra text.

Return this exact JSON:
{
  "total_co2_kg_per_year": <number>,
  "by_species": {
    "<species>": {
      "count": <number>,
      "co2_per_tree_kg": <number>,
      "total_co2_kg": <number>
    }
  },
  "best_species": "<highest CO2 absorber>",
  "summary": "<1 sentence carbon insight for Pakistan>",
  "planting_tip": "<1 tip to maximize CO2 absorption>"
}
''';

    final userPrompt = '''
Species and counts:
${jsonEncode(speciesMap)}

Calculate the CO2 data for these trees planted in Pakistan.
''';

    try {
      debugPrint('GroqService: Calculating CO2 for ${speciesMap.keys.length} species...');

      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.3, // Lower temperature for more factual JSON
              'max_tokens': 2048,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final content = decoded['choices']?[0]?['message']?['content'] as String?;

        if (content == null || content.isEmpty) {
          return const Left('Groq Error: Empty response from AI');
        }

        try {
          final Map<String, dynamic> json = jsonDecode(content);
          debugPrint('GroqService: CO2 Analytics Parsed Successfully');
          return Right(json);
        } catch (e) {
          return Left('Groq Error: Failed to parse CO2 response - $e');
        }
      } else {
        return Left('Groq API Error: status ${response.statusCode}');
      }
    } catch (e) {
      return Left('Groq Exception: ${e.toString()}');
    }
  }
}
