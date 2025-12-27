import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepositoryImpl();
  
  UserModel? _user;
  UserModel? get user => _user;
  String get uid => _user?.id ?? ''; // Helper for transition
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AuthProvider() {
    // _repository.authStateChanges.listen... (Disabled for now as stream is empty)
  }

  Future<void> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();
      _user = await _repository.login(email, password);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      _isLoading = true;
      notifyListeners();
      _user = await _repository.register(email, password, name);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }
}
