import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';

/// Authentification Firebase et profil de l'utilisateur. Responsable : M1.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Émet l'utilisateur connecté, ou null après une déconnexion.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Crée le compte, puis enregistre nom, prénom et e-mail dans Firestore.
  Future<void> signUp({
    required String nom,
    required String prenom,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final profile =
        AppUser(uid: user.uid, nom: nom, prenom: prenom, email: email);
    try {
      await _userDoc(user.uid).set({
        ...profile.toMap(),
        'dateCreation': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));
    } catch (_) {
      // Sans profil, le compte serait incomplet : on l'annule pour que
      // l'utilisateur puisse recommencer avec la même adresse.
      await user.delete();
      rethrow;
    }
  }

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  /// Jeton envoyé au backend par ApiService.
  Future<String?> getToken() async => _auth.currentUser?.getIdToken();

  /// Profil de l'utilisateur connecté, mis à jour en direct.
  /// L'accueil (M2) peut s'en servir pour afficher le nom complet.
  Stream<AppUser?> watchProfile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _userDoc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : AppUser.fromMap(uid, data);
    });
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);
}
