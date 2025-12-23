import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_auth_repository.dart';

class User {
  final String id;
  final String email;
  final String? displayName;
  final String role; // 'free', 'premium', 'admin'

  User({
    required this.id,
    required this.email,
    this.displayName,
    this.role = 'free',
  });
}

abstract class AuthRepository {
  Future<User?> login(String email, String password);
  Future<User?> register(String email, String password);
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updateDisplayName(String displayName);
  Future<void> logout();
  Stream<User?> authStateChanges();
  User? get currentUser;
}

class MockAuthRepository implements AuthRepository {
  User? _user;

  @override
  User? get currentUser => _user;

  @override
  Stream<User?> authStateChanges() async* {
    yield _user;
  }

  @override
  Future<User?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    if (password == 'password') {
      // Simple mock validation
      _user = User(
        id: '1',
        email: email,
        displayName: 'Mock User',
        role: 'premium',
      ); // Default to premium for testing
      return _user;
    }
    throw Exception('Invalid credentials');
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock sending email
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_user != null) {
      _user = User(
        id: _user!.id,
        email: _user!.email,
        displayName: displayName,
        role: _user!.role,
      );
    }
  }

  @override
  Future<User?> register(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = User(id: '2', email: email, role: 'free');
    return _user;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _user = null;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ref.watch(firebaseAuthRepositoryProvider);
});
