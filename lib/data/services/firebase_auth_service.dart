// lib/data/services/firebase_auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirestoreService _firestoreService = FirestoreService();

  // ── Stream ────────────────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ── Email / Password ──────────────────────────────────────────
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(name);
      final user = UserModel(
        uid:       credential.user!.uid,
        name:      name,
        email:     email.trim(),
        phone:     phone,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );
      await _firestoreService.createUser(user);
      await _storeToken();
      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _storeToken();
      return await _firestoreService.getUser(credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Google ────────────────────────────────────────────────────
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn(
        clientId: '444492466609-hobsnjl3cpskh4ueek1eruob30ufli91.apps.googleusercontent.com',
      ).signIn();
      if (googleUser == null) throw Exception('Google sign-in cancelled');
      final googleAuth  = await googleUser.authentication;
      final credential  = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken:     googleAuth.idToken,
      );
      final userCred = await _auth.signInWithCredential(credential);
      await _storeToken();
      return await _getOrCreateUser(userCred.user!,
          name: googleUser.displayName ?? googleUser.email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Facebook ──────────────────────────────────────────────────
  Future<UserModel> signInWithFacebook() async {
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );
      if (result.status != LoginStatus.success) {
        throw Exception('Facebook sign-in failed');
      }
      final credential =
      FacebookAuthProvider.credential(result.accessToken!.tokenString);
      final userCred = await _auth.signInWithCredential(credential);
      final userData = await FacebookAuth.instance.getUserData(
        fields: "name,email,picture.width(200)",
      );
      await _storeToken();
      return await _getOrCreateUser(userCred.user!,
          name: userData['name'] ?? userCred.user!.email ?? '');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Apple ─────────────────────────────────────────────────────
  Future<UserModel> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken:     appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      final userCred = await _auth.signInWithCredential(oauthCredential);
      final fullName = [
        appleCredential.givenName,
        appleCredential.familyName,
      ].where((e) => e != null).join(' ');
      await _storeToken();
      return await _getOrCreateUser(userCred.user!,
          name: fullName.isNotEmpty ? fullName : userCred.user!.email ?? '');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Phone OTP ─────────────────────────────────────────────────
  Future<void> sendOTP({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(_handleAuthException(e));
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<UserModel> verifyOTP({
    required String verificationId,
    required String smsCode,
    required String phone,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final userCred = await _auth.signInWithCredential(credential);
      await _storeToken();
      return await _getOrCreateUser(userCred.user!,
          name: phone, phone: phone);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Password Reset ────────────────────────────────────────────
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
    await _auth.signOut();
    await _storage.deleteAll();
  }

  // ── Helpers ───────────────────────────────────────────────────
  Future<UserModel> _getOrCreateUser(User firebaseUser,
      {String name = '', String phone = ''}) async {
    try {
      return await _firestoreService.getUser(firebaseUser.uid);
    } catch (_) {
      final user = UserModel(
        uid:       firebaseUser.uid,
        name:      name.isNotEmpty ? name : (firebaseUser.displayName ?? ''),
        email:     firebaseUser.email ?? '',
        phone:     phone,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );
      await _firestoreService.createUser(user);
      return user;
    }
  }

  Future<void> _storeToken() async {
    final token = await _auth.currentUser?.getIdToken();
    if (token != null) {
      await _storage.write(key: 'auth_token', value: token);
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':       return 'No account found for this email.';
      case 'wrong-password':       return 'Incorrect password.';
      case 'email-already-in-use': return 'An account already exists with this email.';
      case 'weak-password':        return 'Password is too weak.';
      case 'invalid-email':        return 'Invalid email address.';
      case 'user-disabled':        return 'This account has been disabled.';
      case 'too-many-requests':    return 'Too many attempts. Please try again later.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      default:                     return e.message ?? 'Authentication failed.';
    }
  }
}