import 'package:cloud_firestore/cloud_firestore.dart';

class SuggestionModel {
  final String suggestionID;
  final String suggestionType;
  final String details;
  final DateTime dateGenerated;
  final String status;

  SuggestionModel({
    required this.suggestionID,
    required this.suggestionType,
    required this.details,
    required this.dateGenerated,
    this.status = 'Pending',
  });

  factory SuggestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SuggestionModel(
      suggestionID: doc.id,
      suggestionType: data['suggestionType'] ?? '',
      details: data['details'] ?? '',
      dateGenerated: (data['dateGenerated'] as Timestamp).toDate(),
      status: data['status'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'suggestionType': suggestionType,
      'details': details,
      'dateGenerated': Timestamp.fromDate(dateGenerated),
      'status': status,
    };
  }

  // UML Methods
  Future<void> acceptSuggestion() async {
    // Logic to update status to "Accepted"
  }

  Future<void> dismissSuggestion() async {
    // Logic to update status to "Dismissed"
  }

  static Future<SuggestionModel?> generateSuggestion() async {
    // Logic to generate a new suggestion
    return null;
  }
}
