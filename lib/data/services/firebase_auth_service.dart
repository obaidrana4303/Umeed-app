import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:umeed_app/core/errors/failures.dart';
import 'package:umeed_app/data/models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Future<UserModel> login(String email, String password) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await _getUserData(result.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Login failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? organizationName,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user!;
      await user.updateDisplayName(name);

      final UserModel userModel;
      if (role == 'Organizer') {
        userModel = OrganizerModel(
          uid: user.uid,
          email: email,
          name: name,
          organizationName: organizationName,
          dateRegistered: DateTime.now(),
        );
      } else {
        userModel = VolunteerModel(
          uid: user.uid,
          email: email,
          name: name,
          dateRegistered: DateTime.now(),
        );
      }

      await _firestore.collection('users').doc(user.uid).set({
        ...userModel.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Registration failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<UserModel> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthFailure('Google Sign-In cancelled');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential result =
          await _auth.signInWithCredential(credential);
      final user = result.user!;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        final userModel = VolunteerModel(
          uid: user.uid,
          email: user.email!,
          name: user.displayName,
          photoUrl: user.photoURL,
          dateRegistered: DateTime.now(),
        );
        await _firestore.collection('users').doc(user.uid).set({
          ...userModel.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return userModel;
      } else {
        return UserModel.fromFirestore(userDoc);
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}
    await _googleSignIn.signOut();
  }

  Future<UserModel> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await _getUserData(user.uid);
    } else {
      throw const AuthFailure('No user logged in');
    }
  }

  Future<UserModel> _getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    } else {
      throw const AuthFailure('User data not found');
    }
  }
}
