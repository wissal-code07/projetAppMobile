import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Message en français à afficher pour une erreur Firebase.
String authErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'Le serveur ne répond pas. Vérifiez votre connexion Internet.';
  }
  if (error is! FirebaseAuthException) {
    return 'Une erreur est survenue. Réessayez.';
  }
  switch (error.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'E-mail ou mot de passe incorrect.';
    case 'invalid-email':
      return 'Adresse e-mail invalide.';
    case 'email-already-in-use':
      return 'Un compte existe déjà avec cette adresse e-mail.';
    case 'weak-password':
      return 'Mot de passe trop faible.';
    case 'user-disabled':
      return 'Ce compte est désactivé.';
    case 'too-many-requests':
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
    case 'network-request-failed':
      return 'Pas de connexion Internet.';
    case 'operation-not-allowed':
      return "La connexion par e-mail n'est pas activée dans Firebase.";
    default:
      return 'Une erreur est survenue (${error.code}).';
  }
}
