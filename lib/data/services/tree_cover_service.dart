import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/tree_cover_model.dart';
import '../models/suggestion_model.dart';
import 'dart:async';

enum TreeCoverErrorType {
  network,
  timeout,
  server,
  parsing,
}

class TreeCoverResult {
  final TreeCoverStatus status;
  final TreeCoverResponse? data;
  final TreeCoverErrorType? errorType;
  final String? errorMessage;

  TreeCoverResult({
    required this.status,
    this.data,
    this.errorType,
    this.errorMessage,
  });

  factory TreeCoverResult.initial() =>
      TreeCoverResult(status: TreeCoverStatus.initial);

  factory TreeCoverResult.loading() =>
      TreeCoverResult(status: TreeCoverStatus.loading);

  factory TreeCoverResult.success(TreeCoverResponse data) =>
      TreeCoverResult(status: TreeCoverStatus.success, data: data);

  factory TreeCoverResult.error(
          TreeCoverErrorType type, String message) =>
      TreeCoverResult(
          status: TreeCoverStatus.error, errorType: type, errorMessage: message);
}

enum TreeCoverStatus { initial, loading, success, error }

class TreeCoverService {
  static const String _cloudFunctionUrl =
      'https://analyze-tree-cover-evqkfabilq-el.a.run.app';

  // UML Methods
  Future<SuggestionModel?> generateSuggestion() async {
    // Logic to generate a Suggestion based on tree cover analysis
    return null;
  }

  Future<TreeCoverResult> computeTreeCover({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) async {
    return await analyzeArea(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );
  }

  Future<TreeCoverResult> analyzeArea({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(_cloudFunctionUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'latitude': latitude,
              'longitude': longitude,
              'radius': radiusMeters / 1000.0,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        debugPrint('✅ Cloud Response: ${response.body}');
        final treeCoverData = TreeCoverResponse.fromJson(decoded);
        return TreeCoverResult.success(treeCoverData);
      } else {
        return TreeCoverResult.error(
          TreeCoverErrorType.server,
          'Server returned code ${response.statusCode}: ${response.body}',
        );
      }
    } on TimeoutException {
      return TreeCoverResult.error(
        TreeCoverErrorType.timeout,
        'The analysis request timed out. Please try again or use a smaller radius.',
      );
    } catch (e) {
      debugPrint('❌ TreeCoverService Error: $e');
      return TreeCoverResult.error(
        TreeCoverErrorType.parsing,
        'Analysis parsing error: $e',
      );
    }
  }
}
