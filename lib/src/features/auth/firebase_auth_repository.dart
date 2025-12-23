import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  User? _currentUser;

  FirebaseAuthRepository(this._firebaseAuth, this._firestore) {
    // Initialize with basic user data if available, but role will be 'free' until async fetch completes
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      _currentUser = _mapFirebaseUser(firebaseUser);
    }
  }

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }
      final user = await _fetchUserFromFirestore(firebaseUser);
      _currentUser = user;
      return user;
    });
  }

  @override
  Future<User?> login(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user == null) return null;

    // Ensure user document exists in Firestore
    final userDoc =
        await _firestore.collection('users').doc(credential.user!.uid).get();
    if (!userDoc.exists) {
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'email': email,
        'role': 'free',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final user = await _fetchUserFromFirestore(credential.user!);
    _currentUser = user;
    return user;
  }

  @override
  Future<User?> register(String email, String password) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      // Create user document in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'role': 'free',
        'createdAt': FieldValue.serverTimestamp(),
      });
      final appUser = await _fetchUserFromFirestore(user);
      _currentUser = appUser;
      return appUser;
    }
    return null;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      await user.updateDisplayName(displayName);
      await _firestore.collection('users').doc(user.uid).update({
        'displayName': displayName,
      });
      // Update local cache
      if (_currentUser != null) {
        _currentUser = User(
          id: _currentUser!.id,
          email: _currentUser!.email,
          displayName: displayName,
          role: _currentUser!.role,
        );
      }
    }
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _currentUser = null;
  }

  Future<User> _fetchUserFromFirestore(firebase_auth.User firebaseUser) async {
    try {
      final doc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();
      final data = doc.data();
      final role = data?['role'] as String? ?? 'free';
      final displayName =
          data?['displayName'] as String? ?? firebaseUser.displayName;

      return User(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: displayName,
        role: role,
      );
    } catch (e) {
      // Fallback if Firestore fetch fails
      return _mapFirebaseUser(firebaseUser)!;
    }
  }

  User? _mapFirebaseUser(firebase_auth.User? user) {
    if (user == null) {
      return null;
    }
    return User(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      role: 'free', // Default to free if we can't fetch from Firestore
    );
  }
}

final firebaseAuthRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(
    firebase_auth.FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
});
