import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<AuthUser> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        throw Exception('Gagal masuk. Coba lagi.');
      }
      return _mapUser(firebaseUser);
    } on FirebaseAuthException catch (error) {
      throw Exception(_translateFirebaseError(error));
    }
  }

  Future<AuthUser> register(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw Exception('Gagal membuat akun. Coba lagi.');
      }
      await firebaseUser.updateDisplayName(name);
      await firebaseUser.reload();
      final currentUser = _auth.currentUser ?? firebaseUser;
      return _mapUser(currentUser);
    } on FirebaseAuthException catch (error) {
      throw Exception(_translateFirebaseError(error));
    } catch (error) {
      throw Exception(
        'Gagal membuat akun. Silakan coba lagi. ${error.toString()}',
      );
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  AuthUser? getCurrentUser() {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _mapUser(firebaseUser);
  }

  AuthUser _mapUser(User user) {
    return AuthUser(
      id: user.uid,
      name: user.displayName ?? user.email?.split('@').first ?? 'Pengguna',
      email: user.email ?? '',
      profilePhotoPath: null,
    );
  }

  String _translateFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
        return 'Email atau kata sandi salah.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah.';
      default:
        return error.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }
}
