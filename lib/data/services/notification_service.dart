import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final String notificationID;
  final String messageContent;
  final DateTime timestamp;

  NotificationService({
    required this.notificationID,
    required this.messageContent,
    required this.timestamp,
  });

  // UML Methods
  Future<void> sendNotification(String userID, String title, String body) async {
    // Logic to send push or local notification
  }

  Future<void> scheduleReminder(DateTime time, String message) async {
    // Logic to schedule a reminder
  }

  Future<void> logNotification() async {
    // Logic to save notification to Firestore
    await FirebaseFirestore.instance.collection('notifications').add({
      'messageContent': messageContent,
      'timestamp': Timestamp.fromDate(timestamp),
    });
  }
}
