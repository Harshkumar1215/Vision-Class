import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseDatabase? database})
    : auth = auth ?? FirebaseAuth.instance,
      database = database ?? FirebaseDatabase.instance;

  final FirebaseAuth auth;
  final FirebaseDatabase database;

  Stream<User?> get authStateChanges => auth.authStateChanges();
  User? get currentUser => auth.currentUser;

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required int selectedClass,
  }) async {
    if (selectedClass < 8 || selectedClass > 10) {
      throw ArgumentError.value(selectedClass, 'selectedClass');
    }
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    await database.ref('users/${user.uid}').set({
      'displayName': name.trim(),
      'email': email.trim().toLowerCase(),
      'selectedClass': selectedClass,
      'accountStatus': 'active',
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
    });
    await user.sendEmailVerification();
  }

  Future<void> login(String email, String password) =>
      auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  static Future<void>? _googleInitialization;

  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) return auth.signInWithPopup(GoogleAuthProvider());
    final google = GoogleSignIn.instance;
    try {
      await (_googleInitialization ??= google.initialize());
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
    try {
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        throw FirebaseAuthException(
          code: 'missing-google-token',
          message: 'Google sign-in could not get an account token.',
        );
      }
      return await auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) =>
      auth.sendPasswordResetEmail(email: email.trim());

  Future<void> resendVerification() async {
    await currentUser?.sendEmailVerification();
  }

  Future<void> reloadUser() async {
    await currentUser?.reload();
  }

  Future<Map<String, dynamic>?> loadProfile(String uid) async {
    final snapshot = await database.ref('users/$uid').get();
    if (!snapshot.exists) return null;
    return Map<String, dynamic>.from(snapshot.value! as Map);
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return database.ref('users/$uid').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return Map<String, dynamic>.from(value);
    });
  }

  Future<void> claimInitialClass(int classNumber) async {
    if (classNumber < 8 || classNumber > 10) {
      throw ArgumentError.value(classNumber, 'classNumber');
    }
    final uid = currentUser!.uid;
    final existing = await database.ref('users/$uid/selectedClass').get();
    if (existing.exists) {
      throw StateError('The registered class is locked.');
    }
    await database.ref('users/$uid').update({
      'selectedClass': classNumber,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<bool> isTeacher(String uid) async {
    final snapshot = await database.ref('roles/$uid/role').get();
    return snapshot.value == 'teacher' || snapshot.value == 'admin';
  }

  Future<void> logout() => auth.signOut();
}

String readableAuthError(Object error) {
  if (error is GoogleSignInException) {
    return 'Google sign-in could not start. Try again or use email and password.';
  }
  if (error is! FirebaseAuthException) {
    return 'Something went wrong. Try again.';
  }
  return switch (error.code) {
    'invalid-email' => 'Enter a valid email address.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Invalid email or password.',
    'email-already-in-use' => 'An account already exists with this email.',
    'weak-password' => 'Use a stronger password with at least 6 characters.',
    'too-many-requests' => 'Too many attempts. Please try again later.',
    'network-request-failed' => 'Check your internet connection and try again.',
    'web-context-cancelled' ||
    'popup-closed-by-user' => 'Google sign-in was cancelled.',
    _ => error.message ?? 'Authentication failed. Try again.',
  };
}
