import '../models/user_model.dart';
import '../services/auth_service.dart';

abstract class AuthRepository {
  Stream<UserModel?> get authStateChanges;
  UserModel? get currentUser;
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String email, String password, String name);
  Future<void> logout();
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService = AuthService();

  @override
  Stream<UserModel?> get authStateChanges => _authService.authStateChanges;

  @override
  // This is tricky as AuthService is stateless now. 
  // We rely on AuthProvider to hold state or we can make AuthService hold it. 
  // For now return null or update AuthService.
  UserModel? get currentUser => null; 

  @override
  Future<UserModel> login(String email, String password) async {
    return await _authService.signIn(email, password);
  }

  @override
  Future<UserModel> register(String email, String password, String name) async {
    return await _authService.signUp(email, password, name);
  }

  @override
  Future<void> logout() async {
    await _authService.signOut();
  }
}
