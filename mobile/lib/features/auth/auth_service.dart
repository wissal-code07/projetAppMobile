/// Authentification Firebase. Responsable : M1.
abstract class AuthService {
  Future<void> signUp({
    required String nom,
    required String prenom,
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Jeton envoyé au backend par ApiService.
  Future<String?> getToken();
}
