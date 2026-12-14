
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Register user
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    UserCredential result =
        await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = result.user!;

    try {
      // Save user profile in Firestore
      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': role,
        'emailVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Send email verification
      await user.sendEmailVerification();
    } catch (e) {
      // Keep the account available for retry if saving failed.
      rethrow;
    } finally {
      await _auth.signOut();
    }
  }

  // Login user
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    UserCredential result =
        await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = result.user!;

    // Refresh verification status from Firebase
    await user.reload();
    final refreshedUser = _auth.currentUser!;

    if (!refreshedUser.emailVerified) {
      await _auth.signOut();
      throw Exception(
        'Please verify your email before logging in. Check your inbox.',
      );
    }

    final doc = await _db
        .collection('users')
        .doc(refreshedUser.uid)
        .get();

    if (!doc.exists) {
      await _auth.signOut();
      throw Exception('User profile not found in Firestore.');
    }

    // Update verified status
    await doc.reference.update({
      'emailVerified': true,
    });

    return doc.get('role').toString();
  }

  // Get current user's role
  Future<String?> getUserRole() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    await user.reload();

    final refreshedUser = _auth.currentUser!;

    if (!refreshedUser.emailVerified) {
      return null;
    }

    final doc = await _db
        .collection('users')
        .doc(refreshedUser.uid)
        .get();

    if (!doc.exists) return null;

    return doc.get('role').toString();
  }

  // Resend verification email
  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please register or log in first.');
    }

    await user.sendEmailVerification();
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;
}
