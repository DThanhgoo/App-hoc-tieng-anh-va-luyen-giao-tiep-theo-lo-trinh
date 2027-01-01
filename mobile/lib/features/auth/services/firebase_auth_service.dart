import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/google_auth_failure.dart';

class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleSignInInitialization;
  bool _googleAccountAuthenticated = false;

  FirebaseAuthService(this._firebaseAuth, {GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<String?> getIdToken() async {
    return _firebaseAuth.currentUser?.getIdToken();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    late final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      throw _mapGoogleSignInException(error);
    }

    _googleAccountAuthenticated = true;
    try {
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const GoogleAuthException(GoogleAuthFailure.configuration);
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      if (userCredential.user == null) {
        throw const GoogleAuthException(GoogleAuthFailure.unknown);
      }
    } catch (_) {
      await _googleSignIn.signOut();
      _googleAccountAuthenticated = false;
      rethrow;
    }
  }

  Future<void> _initializeGoogleSignIn() async {
    try {
      await (_googleSignInInitialization ??= _googleSignIn.initialize());
    } catch (error) {
      _googleSignInInitialization = null;
      if (error is GoogleSignInException) {
        throw _mapGoogleSignInException(error);
      }
      rethrow;
    }
  }

  GoogleAuthException _mapGoogleSignInException(GoogleSignInException error) {
    return GoogleAuthException(switch (error.code) {
      GoogleSignInExceptionCode.canceled => GoogleAuthFailure.cancelled,
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        GoogleAuthFailure.configuration,
      GoogleSignInExceptionCode.uiUnavailable => GoogleAuthFailure.unavailable,
      _ => GoogleAuthFailure.unknown,
    });
  }

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase did not return the created user.');
    }
    await user.updateDisplayName(displayName);
    await user.getIdToken(true);
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    final hasGoogleAccount =
        _googleAccountAuthenticated ||
        _firebaseAuth.currentUser?.providerData.any(
              (provider) =>
                  provider.providerId == GoogleAuthProvider.PROVIDER_ID,
            ) ==
            true;
    if (hasGoogleAccount) {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
      _googleAccountAuthenticated = false;
    }
    await _firebaseAuth.signOut();
  }
}
