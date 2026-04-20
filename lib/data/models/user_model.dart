import 'package:cloud_firestore/cloud_firestore.dart';

abstract class UserModel {
  final String uid;
  final String email;
  final String? name;
  final String? photoUrl;
  final String role;
  final DateTime? dateRegistered;

  final String? phoneNumber;

  const UserModel({
    required this.uid,
    required this.email,
    this.name,
    this.photoUrl,
    required this.role,
    this.dateRegistered,
    this.phoneNumber,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final role = data['role'] ?? 'Volunteer';
    
    if (role == 'Organizer') {
      return OrganizerModel.fromMap(data, doc.id);
    } else {
      return VolunteerModel.fromMap(data, doc.id);
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'role': role,
      'dateRegistered': dateRegistered != null ? Timestamp.fromDate(dateRegistered!) : null,
      'phoneNumber': phoneNumber,
    };
  }

  // UML Methods
  Future<void> registration();
  Future<void> login();
  Future<void> logout();
  Future<void> updateUserProfile();
}

class OrganizerModel extends UserModel {
  final String? organizationName;

  const OrganizerModel({
    required String uid,
    required String email,
    String? name,
    String? photoUrl,
    DateTime? dateRegistered,
    String? phoneNumber,
    this.organizationName,
  }) : super(
          uid: uid,
          email: email,
          name: name,
          photoUrl: photoUrl,
          role: 'Organizer',
          dateRegistered: dateRegistered,
          phoneNumber: phoneNumber,
        );

  factory OrganizerModel.fromMap(Map<String, dynamic> data, String id) {
    return OrganizerModel(
      uid: id,
      email: data['email'] ?? '',
      name: data['name'],
      photoUrl: data['photoUrl'],
      organizationName: data['organizationName'],
      dateRegistered: (data['dateRegistered'] as Timestamp?)?.toDate(),
      phoneNumber: data['phoneNumber'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map['organizationName'] = organizationName;
    return map;
  }

  // UML Organizer Methods
  Future<void> createCampaign() async {}
  Future<void> manageCampaign() async {}
  Future<void> verifyRecord() async {}
  Future<void> getCampaignRecords() async {}

  @override
  Future<void> registration() async {}
  @override
  Future<void> login() async {}
  @override
  Future<void> logout() async {}
  @override
  Future<void> updateUserProfile() async {}
}

class VolunteerModel extends UserModel {
  final int totalTreesPlanted;

  const VolunteerModel({
    required String uid,
    required String email,
    String? name,
    String? photoUrl,
    DateTime? dateRegistered,
    String? phoneNumber,
    this.totalTreesPlanted = 0,
  }) : super(
          uid: uid,
          email: email,
          name: name,
          photoUrl: photoUrl,
          role: 'Volunteer',
          dateRegistered: dateRegistered,
          phoneNumber: phoneNumber,
        );

  factory VolunteerModel.fromMap(Map<String, dynamic> data, String id) {
    return VolunteerModel(
      uid: id,
      email: data['email'] ?? '',
      name: data['name'],
      photoUrl: data['photoUrl'],
      totalTreesPlanted: data['totalTreesPlanted'] ?? 0,
      dateRegistered: (data['dateRegistered'] as Timestamp?)?.toDate(),
      phoneNumber: data['phoneNumber'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map['totalTreesPlanted'] = totalTreesPlanted;
    return map;
  }

  // UML Volunteer Methods
  Future<void> createPlantingRecord() async {}
  Future<void> joinCampaign() async {}
  Future<void> viewImpactDashboard() async {}
  Future<void> manageNotifications() async {}
  Future<void> viewMap() async {}
  Future<void> getPlantingRecords() async {}

  @override
  Future<void> registration() async {}
  @override
  Future<void> login() async {}
  @override
  Future<void> logout() async {}
  @override
  Future<void> updateUserProfile() async {}
}
