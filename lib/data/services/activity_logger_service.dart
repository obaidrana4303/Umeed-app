import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class ActivityLoggerService {
  static final ActivityLoggerService instance = ActivityLoggerService._internal();
  factory ActivityLoggerService() => instance;
  ActivityLoggerService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<Map<String, dynamic>> _queue = [];
  Timer? _flushTimer;
  String? _currentUserId;

  /// Sets the user ID for logging.
  void setUserId(String userId) {
    _currentUserId = userId;
  }

  /// Logs an activity to the in-memory queue.
  void logActivity(
    String type, {
    Map<String, dynamic>? metadata,
  }) {
    if (_currentUserId == null) return;

    final event = {
      'activityType': type,
      'timestamp': FieldValue.serverTimestamp(),
      'metadata': metadata ?? {},
    };

    _queue.add(event);
    debugPrint('WAVE: Activity queued: $type. Queue size: ${_queue.length}');

    // Flush if queue reaches 5 events
    if (_queue.length >= 5) {
      flush();
    } else {
      _resetTimer();
    }
  }

  /// Resets the 2-minute inactivity timer.
  void _resetTimer() {
    _flushTimer?.cancel();
    _flushTimer = Timer(const Duration(minutes: 2), () {
      if (_queue.isNotEmpty) {
        debugPrint('WAVE: Flushing activity queue due to inactivity timer.');
        flush();
      }
    });
  }

  /// Flushes all queued activities to Firestore in a single Batch Write.
  Future<void> flush() async {
    if (_queue.isEmpty || _currentUserId == null) return;

    final batch = _firestore.batch();
    final collection = _firestore
        .collection('users')
        .doc(_currentUserId)
        .collection('activities');

    // Create a copy of the queue and clear the original immediately
    // to prevent duplicate writes during async operation.
    final eventsToFlush = List<Map<String, dynamic>>.from(_queue);
    _queue.clear();
    _flushTimer?.cancel();

    debugPrint('WAVE: Flushing ${eventsToFlush.length} activities to Firestore...');

    for (var event in eventsToFlush) {
      final docRef = collection.doc();
      batch.set(docRef, event);
    }

    try {
      await batch.commit();
      debugPrint('WAVE: Successfully flushed activities.');
    } catch (e) {
      debugPrint('WAVE_ERROR: Failed to flush activities: $e');
      // Re-add to queue if failed? (Optional: keep simple for now)
    }
  }
}
