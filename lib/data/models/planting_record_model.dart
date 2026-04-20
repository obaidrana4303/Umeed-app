import 'package:cloud_firestore/cloud_firestore.dart';

class CareSchedule {
  final double wateringFrequencyDays;
  final DateTime? nextWateringDue;
  final DateTime? lastCalculated;
  final List<String> calculationReasons;
  final Map<String, dynamic>? weatherSnapshot;

  const CareSchedule({
    this.wateringFrequencyDays = 3.0,
    this.nextWateringDue,
    this.lastCalculated,
    this.calculationReasons = const [],
    this.weatherSnapshot,
  });

  factory CareSchedule.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const CareSchedule();
    return CareSchedule(
      wateringFrequencyDays: (data['wateringFrequencyDays'] ?? 3.0).toDouble(),
      nextWateringDue: (data['nextWateringDue'] as Timestamp?)?.toDate(),
      lastCalculated: (data['lastCalculated'] as Timestamp?)?.toDate(),
      calculationReasons:
          (data['calculationReasons'] as List<dynamic>?)?.cast<String>() ?? [],
      weatherSnapshot: data['weatherSnapshot'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wateringFrequencyDays': wateringFrequencyDays,
      'nextWateringDue': nextWateringDue != null
          ? Timestamp.fromDate(nextWateringDue!)
          : null,
      'lastCalculated': lastCalculated != null
          ? Timestamp.fromDate(lastCalculated!)
          : null,
      'calculationReasons': calculationReasons,
      'weatherSnapshot': weatherSnapshot,
    };
  }
}

class PlantingRecordModel {
  final String recordID;
  final String userId; // Added for ownership
  final String species;
  final String locationName;
  final double initialHeight;
  final double latitude;
  final double longitude;
  final DateTime datePlanted;
  final String? photoUrl;
  final String verificationStatus;
  final bool isAlive;
  final String healthStatus;
  final String additionalNotes;
  final String? campaignId;
  final String? underWhichCampaign;
  final CareSchedule careSchedule;

  const PlantingRecordModel({
    required this.recordID,
    required this.userId,
    required this.species,
    required this.locationName,
    required this.initialHeight,
    required this.latitude,
    required this.longitude,
    required this.datePlanted,
    this.photoUrl,
    this.verificationStatus = 'Pending',
    this.isAlive = true,
    this.healthStatus = 'Healthy',
    this.additionalNotes = '',
    this.campaignId,
    this.underWhichCampaign,
    this.careSchedule = const CareSchedule(),
  });

  factory PlantingRecordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantingRecordModel(
      recordID: doc.id,
      userId: data['userId'] ?? 'anonymous',
      species: data['species'] ?? '',
      locationName: data['locationName'] ?? '',
      initialHeight: (data['initialHeight'] ?? 0.0).toDouble(),
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      datePlanted: (data['datePlanted'] as Timestamp).toDate(),
      photoUrl: data['photoUrl'],
      verificationStatus: data['verificationStatus'] ?? 'Pending',
      isAlive: data['isAlive'] ?? true,
      healthStatus: data['healthStatus'] ?? 'Healthy',
      additionalNotes: data['additionalNotes'] ?? '',
      campaignId: data['campaignId'],
      underWhichCampaign: data['under which campaigns'],
      careSchedule: CareSchedule.fromMap(data['careSchedule']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'species': species,
      'locationName': locationName,
      'initialHeight': initialHeight,
      'latitude': latitude,
      'longitude': longitude,
      'datePlanted': Timestamp.fromDate(datePlanted),
      'photoUrl': photoUrl,
      'verificationStatus': verificationStatus,
      'isAlive': isAlive,
      'healthStatus': healthStatus,
      'additionalNotes': additionalNotes,
      'campaignId': campaignId,
      'under which campaigns': underWhichCampaign,
      'careSchedule': careSchedule.toMap(),
    };
  }

  // UML Status (bool)
  bool get status => isAlive;

  // UML Methods
  Future<void> uploadPhoto(String filePath) async {
    // Logic to upload photo to Firebase Storage
  }

  Future<void> saveRecord() async {
    // Logic to save record to Firestore
  }

  Future<void> updateStatus(String newStatus) async {
    // Logic to update verificationStatus or isAlive
  }

  bool validateDetails(Map<String, dynamic> details) {
    // Logic to validate record details
    return true;
  }
}
