import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/user.dart';

class AuthService extends GetxService {
  static AuthService get instance => Get.find<AuthService>();

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user observable
  Rx<firebase_auth.User?> _firebaseUser = Rx<firebase_auth.User?>(null);
  Rx<User?> _currentUser = Rx<User?>(null);

  firebase_auth.User? get firebaseUser => _firebaseUser.value;
  User? get currentUser => _currentUser.value;
  bool get isLoggedIn => _firebaseUser.value != null;

  @override
  void onInit() {
    super.onInit();
    // Listen to Firebase Auth state changes
    _firebaseUser.bindStream(_auth.authStateChanges());

    // Listen to user changes and update current user
    ever(_firebaseUser, _setInitialScreen);
  }

  void _setInitialScreen(firebase_auth.User? user) async {
    // Wait a bit to ensure GetMaterialApp is fully initialized
    await Future.delayed(const Duration(milliseconds: 100));

    if (user == null) {
      _currentUser.value = null;
      if (Get.context != null) {
        Get.offAllNamed('/login');
      }
    } else {
      await _loadUserData(user.uid);
      if (Get.context != null) {
        Get.offAllNamed('/home');
      }
    }
  }

  // Load user data from Firestore
  Future<void> _loadUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _currentUser.value = User.fromJson(doc.data()!);
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  // Register with email and password
  Future<String?> registerWithEmailAndPassword(
    RegisterData registerData,
  ) async {
    try {
      // Create user account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: registerData.email,
        password: registerData.password,
      );

      if (credential.user != null) {
        // Create user document in Firestore
        final user = User(
          id: credential.user!.uid,
          email: registerData.email,
          name: registerData.name,
          phone: registerData.phone,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(user.id).set(user.toJson());

        // Update display name
        await credential.user!.updateDisplayName(registerData.name);

        _currentUser.value = user;
        return null; // Success
      }

      return 'Failed to create account';
    } on firebase_auth.FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  // Sign in with email and password
  Future<String?> signInWithEmailAndPassword(
    AuthCredentials credentials,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: credentials.email,
        password: credentials.password,
      );

      if (credential.user != null) {
        // Update last login time
        await _firestore.collection('users').doc(credential.user!.uid).update({
          'lastLoginAt': DateTime.now().toIso8601String(),
        });

        await _loadUserData(credential.user!.uid);
        return null; // Success
      }

      return 'Failed to sign in';
    } on firebase_auth.FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _currentUser.value = null;
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  // Reset password
  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Success
    } on firebase_auth.FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  // Update user profile
  Future<String?> updateUserProfile({String? name, String? phone}) async {
    try {
      final user = _currentUser.value;
      if (user == null || firebaseUser == null) {
        return 'User not logged in';
      }

      final updates = <String, dynamic>{};
      if (name != null && name != user.name) {
        updates['name'] = name;
        await firebaseUser!.updateDisplayName(name);
      }
      if (phone != null && phone != user.phone) {
        updates['phone'] = phone;
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(user.id).update(updates);
        _currentUser.value = user.copyWith(
          name: name ?? user.name,
          phone: phone ?? user.phone,
        );
      }

      return null; // Success
    } catch (e) {
      return 'Failed to update profile: $e';
    }
  }

  // Convert Firebase Auth errors to user-friendly messages
  String _getErrorMessage(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not allowed.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}
