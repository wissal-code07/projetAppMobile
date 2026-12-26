/// Document users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) => AppUser(
        uid: uid,
        nom: data['nom'] as String? ?? '',
        prenom: data['prenom'] as String? ?? '',
        email: data['email'] as String? ?? '',
      );

  final String uid;
  final String nom;
  final String prenom;
  final String email;

  String get nomComplet => '$prenom $nom';

  Map<String, dynamic> toMap() =>
      {'nom': nom, 'prenom': prenom, 'email': email};
}
