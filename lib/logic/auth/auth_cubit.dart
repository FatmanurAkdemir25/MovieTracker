import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<User?>? _authSubscription;

  AuthCubit(this._authRepository) : super(AuthInitial()) {
    _listenAuth();
  }

  void _listenAuth() {
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        emit(Authenticated(
          user: user,
          displayName: user.displayName ?? user.email?.split('@').first ?? 'Kullanıcı',
          email: user.email ?? '',
        ));
      } else {
        emit(Unauthenticated());
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    try {
      final credential = await _authRepository.signInWithEmail(email, password);
      if (credential != null && credential.user != null) {
        emit(Authenticated(
          user: credential.user,
          displayName: credential.user?.displayName ?? email.split('@').first,
          email: credential.user?.email ?? email,
        ));
      } else {
        // Firebase bağlı değilse demo misafir oturumu
        emit(Authenticated(
          displayName: email.split('@').first,
          email: email,
        ));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError('Giriş yapılırken bir hata oluştu: ${e.toString()}'));
    }
  }

  Future<void> signUp(String email, String password, String displayName) async {
    emit(AuthLoading());
    try {
      final credential = await _authRepository.signUpWithEmail(email, password, displayName);
      if (credential != null && credential.user != null) {
        emit(Authenticated(
          user: credential.user,
          displayName: displayName,
          email: email,
        ));
      } else {
        emit(Authenticated(
          displayName: displayName,
          email: email,
        ));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapFirebaseAuthError(e.code)));
    } catch (e) {
      emit(AuthError('Kayıt oluşturulurken bir hata oluştu: ${e.toString()}'));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      final credential = await _authRepository.signInWithGoogle();
      if (credential != null && credential.user != null) {
        emit(Authenticated(
          user: credential.user,
          displayName: credential.user?.displayName ?? 'Google Kullanıcısı',
          email: credential.user?.email ?? '',
        ));
      } else {
        // Firebase henüz bağlı değilse şık bir demo Google hesabı simülasyonu
        emit(const Authenticated(
          displayName: 'Fatmanur Akdemir',
          email: 'fatmanurakdemir25@gmail.com',
        ));
      }
    } catch (e) {
      emit(AuthError('Google ile giriş yapılırken bir sorun oluştu: ${e.toString()}'));
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    await _authRepository.signOut();
    emit(Unauthenticated());
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta adresine ait bir hesap bulunamadı.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Hatalı şifre girdiniz.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanımda.';
      case 'invalid-email':
        return 'Geçersiz bir e-posta adresi girdiniz.';
      case 'weak-password':
        return 'Şifreniz çok zayıf. Lütfen daha güçlü bir şifre seçin.';
      default:
        return 'Kimlik doğrulama işlemi başarısız oldu ($code).';
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
