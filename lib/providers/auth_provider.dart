import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isLoading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
 
  Future<void> restore() async {
    try {
      _user = await _repository.restore();
    } on AppException {
      _user = null; 
    }
    notifyListeners();
  }

  Future<bool> login(String phone, String password) =>
      _run(() => _repository.login(phone, password));

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
  }) =>
      _run(
        () => _repository.register(
          name: name,
          phone: phone,
          password: password,
        ),
      );

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }
 
  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await action();
      return true;
    } on AppException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
