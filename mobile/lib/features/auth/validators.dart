/// Vérifications des champs. Renvoient null si la valeur est correcte.
class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Champ obligatoire' : null;

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Champ obligatoire';
    return _email.hasMatch(text) ? null : 'Adresse e-mail invalide';
  }

  static String? newPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Champ obligatoire';
    return value!.length < 6 ? 'Au moins 6 caractères' : null;
  }
}
