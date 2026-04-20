// Firebase Service Template
// This file shows how to integrate Firebase with the app

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_models.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // User Management
  static Future<String> getUserName() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data()?['name'] ?? 'User';
    }
    return 'Guest';
  }
  
  static Future<double> getUserCO2() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return (doc.data()?['co2Saved'] ?? 0).toDouble();
    }
    return 0.0;
  }
  
  static Future<int> getUserTrees() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _firestore
          .collection('trees')
          .where('userId', isEqualTo: user.uid)
          .get();
      return snapshot.docs.length;
    }
    return 0;
  }
  
  // Trees Management
  static Future<List<TreeModel>> getTrees() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _firestore
          .collection('trees')
          .where('userId', isEqualTo: user.uid)
          .get();
      
      return snapshot.docs
          .map((doc) => TreeModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    }
    return [];
  }
  
  static Future<TreeModel?> getTreeById(String treeId) async {
    final doc = await _firestore.collection('trees').doc(treeId).get();
    if (doc.exists) {
      return TreeModel.fromJson({...doc.data()!, 'id': doc.id});
    }
    return null;
  }
  
  static Future<void> addTree(TreeModel tree) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('trees').add({
        ...tree.toJson(),
        'userId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
  
  static Future<void> removeTree(String treeId) async {
    await _firestore.collection('trees').doc(treeId).delete();
  }
  
  // Campaigns Management
  static Future<List<CampaignModel>> getCampaigns() async {
    final snapshot = await _firestore
        .collection('campaigns')
        .orderBy('date', descending: true)
        .get();
    
    return snapshot.docs
        .map((doc) => CampaignModel.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }
  
  static Future<void> createCampaign(String name, int target) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('campaigns').add({
        'name': name,
        'targetTrees': target,
        'currentTrees': 0,
        'date': DateTime.now().toString().substring(0, 10),
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
  
  // Zones Management
  static Future<List<ZoneModel>> getZones() async {
    final snapshot = await _firestore.collection('zones').get();
    
    return snapshot.docs
        .map((doc) => ZoneModel.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }
  
  // Activities Management
  static Future<void> logCareActivity(String treeId, String activity) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('activities').add({
        'treeId': treeId,
        'userId': user.uid,
        'action': activity,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }
  
  static Future<List<ActivityModel>> getActivities() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _firestore
          .collection('activities')
          .where('userId', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();
      
      return snapshot.docs
          .map((doc) => ActivityModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    }
    return [];
  }
  
  // Leaderboard
  static Future<List<LeaderboardModel>> getLeaderboard() async {
    final snapshot = await _firestore
        .collection('users')
        .orderBy('totalTrees', descending: true)
        .limit(10)
        .get();
    
    final currentUser = _auth.currentUser;
    
    return snapshot.docs.asMap().entries.map((entry) {
      final index = entry.key;
      final doc = entry.value;
      return LeaderboardModel(
        rank: (index + 1).toString(),
        name: doc.data()['name'] ?? 'User',
        trees: doc.data()['totalTrees'] ?? 0,
        isCurrentUser: doc.id == currentUser?.uid,
      );
    }).toList();
  }
}
