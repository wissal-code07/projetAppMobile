/// Sons de réussite et d'erreur. Responsable : M3.
abstract class SoundService {
  Future<void> playSuccess();

  Future<void> playError();
}
