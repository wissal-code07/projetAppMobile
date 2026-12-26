import 'dart:convert';

import 'package:http/http.dart' as http;

/// Appels au backend. Le format est décrit dans docs/api.md.
class ApiService {
  ApiService({required this.getToken, http.Client? client})
      : _client = client ?? http.Client();

  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Fournit le jeton Firebase de l'utilisateur connecté (M1).
  final Future<String?> Function() getToken;
  final http.Client _client;

  Future<List<dynamic>> getGames() async =>
      await _send('GET', '/games') as List<dynamic>;

  Future<Map<String, dynamic>> classify(List<int> imageBytes) =>
      _post('/classify', {'image_base64': base64Encode(imageBytes)});

  Future<Map<String, dynamic>> validate({
    required String jeu,
    required String cible,
    required String label,
    required double confiance,
  }) =>
      _post('/validate', {
        'jeu': jeu,
        'cible': cible,
        'label': label,
        'confiance': confiance,
      });

  Future<Map<String, dynamic>> saveResult({
    required String jeu,
    required String cible,
    required int tentatives,
    required bool reussi,
  }) =>
      _post('/results', {
        'jeu': jeu,
        'cible': cible,
        'tentatives': tentatives,
        'reussi': reussi,
      });

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async =>
      await _send('POST', path, body) as Map<String, dynamic>;

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final token = await getToken();
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);

    final streamed =
        await _client.send(request).timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw ApiException(response.statusCode, response.body);
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'Erreur $statusCode : $message';
}
