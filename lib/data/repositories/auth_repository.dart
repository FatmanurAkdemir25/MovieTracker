import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movie_tracker/data/models/user_profile.dart';
import 'package:movie_tracker/data/datasources/remote/firestore_data_source.dart';

class AuthRepository {
  final FirestoreDataSource _firestoreDataSource;
  FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthRepository(this._firestoreDataSource) {
    if (Firebase.apps.isNotEmpty) {
      _auth = FirebaseAuth.instance;
    }
  }

  bool get _isFirebaseActive => _auth != null && Firebase.apps.isNotEmpty;

  Stream<User?> get authStateChanges {
    if (!_isFirebaseActive) {
      return Stream.value(null);
    }
    return _auth!.authStateChanges();
  }

  User? get currentUser => _isFirebaseActive ? _auth!.currentUser : null;

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    if (!_isFirebaseActive) {
      return null;
    }
    return await _auth!.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential?> signUpWithEmail(String email, String password, String displayName) async {
    if (!_isFirebaseActive) {
      return null;
    }
    final credential = await _auth!.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    if (credential.user != null) {
      await credential.user!.updateDisplayName(displayName);
      final profile = UserProfile(
        userId: credential.user!.uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now().toIso8601String(),
      );
      await _firestoreDataSource.saveUserProfile(profile);
    }

    return credential;
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (!_isFirebaseActive) {
      return null;
    }

    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // Kullanıcı iptal etti

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth!.signInWithCredential(credential);
    if (userCredential.user != null) {
      final profile = UserProfile(
        userId: userCredential.user!.uid,
        email: userCredential.user!.email ?? '',
        displayName: userCredential.user!.displayName ?? googleUser.displayName ?? 'Google Kullanıcısı',
        photoUrl: userCredential.user!.photoURL ?? googleUser.photoUrl,
        createdAt: DateTime.now().toIso8601String(),
      );
      await _firestoreDataSource.saveUserProfile(profile);
    }

    return userCredential;
  }

  Future<void> sendPasswordReset(String email) async {
    if (!_isFirebaseActive) return;
    await _auth!.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    if (_isFirebaseActive) {
      await Future.wait([
        _auth!.signOut(),
        _googleSignIn.signOut(),
      ]);
    }
  }
}
