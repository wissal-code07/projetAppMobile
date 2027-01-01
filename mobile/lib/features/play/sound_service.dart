import 'package:audioplayers/audioplayers.dart';

/// Sons de réussite et d'erreur. Responsable : M3.
abstract class SoundService {
  Future<void> playSuccess();
  Future<void> playError();
  void dispose();
}

class AssetSoundService implements SoundService {
  final _player = AudioPlayer();

  @override
  Future<void> playSuccess() =>
      _player.play(AssetSource('sounds/success.wav'));

  @override
  Future<void> playError() => _player.play(AssetSource('sounds/error.wav'));

  @override
  void dispose() => _player.dispose();
}