import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.authService, required this.localStorage}) {
    _restoreSession();
  }

  final AuthService authService;
  final LocalStorageService localStorage;

  AuthUser? user;
  bool isLoading = false;
  String? errorMessage;

  bool get isAuthenticated => user != null;

  Future<void> _restoreSession() async {
    final firebaseUser = authService.getCurrentUser();
    if (firebaseUser != null) {
      final savedUser = await localStorage.getSavedUser();
      user = AuthUser(
        id: firebaseUser.id,
        name: firebaseUser.name,
        email: firebaseUser.email,
        profilePhotoPath: savedUser?.profilePhotoPath,
      );
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final result = await authService.login(email.trim(), password.trim());
      user = result;
      await localStorage.saveUser(result);
      errorMessage = null;
      _setLoading(false);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    try {
      final result = await authService.register(
        name.trim(),
        email.trim(),
        password.trim(),
      );
      user = result;
      await localStorage.saveUser(result);
      errorMessage = null;
      _setLoading(false);
      return true;
    } catch (error) {
      errorMessage = error.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await authService.logout();
    await localStorage.clearUser();
    user = null;
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String path) async {
    if (user == null) return;
    user = AuthUser(
      id: user!.id,
      name: user!.name,
      email: user!.email,
      profilePhotoPath: path,
    );
    await localStorage.saveUser(user!);
    notifyListeners();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
