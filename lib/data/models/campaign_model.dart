import 'package:cloud_firestore/cloud_firestore.dart';

class CampaignModel {
  final String campaignID;
  final String campaignName;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final int plantingGoal;
  final String status;
  final String createdBy;

  CampaignModel({
    required this.campaignID,
    required this.campaignName,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.plantingGoal,
    required this.status,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'campaignID': campaignID,
      'campaignName': campaignName,
      'location': location,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'plantingGoal': plantingGoal,
      'status': status,
      'createdBy': createdBy,
    };
  }

  factory CampaignModel.fromMap(Map<String, dynamic> map) {
    return CampaignModel(
      campaignID: map['campaignID'] ?? '',
      campaignName: map['campaignName'] ?? '',
      location: map['location'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      plantingGoal: map['plantingGoal']?.toInt() ?? 0,
      status: map['status'] ?? 'Upcoming',
      createdBy: map['createdBy'] ?? '',
    );
  }

  // UML Methods
  Future<void> publishCampaign() async {
    // Logic to update status to "Published" in Firestore
  }

  Future<void> addVolunteer(String volunteerID) async {
    // Logic to add volunteer to campaign in Firestore
  }

  Future<double> getCampaignProgress() async {
    // Logic to calculate progress based on planting records
    return 0.0;
  }
}
