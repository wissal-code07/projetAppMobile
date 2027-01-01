import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'round_data.dart';
import 'sound_service.dart';

class RoundScreen extends StatefulWidget {
  const RoundScreen({super.key, required this.rounds});
  final List<RoundData> rounds;

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> {
  final SoundService _sounds = AssetSoundService();
  Timer? _timer;
  late DateTime _end;
  int _index = 0;
  int _score = 0;
  int _left = 0;
  bool _busy = false; // checking or waiting 3 s
  bool _over = false;
  String _message = '';
  File? _photo;

  RoundData get _round => widget.rounds[_index];

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sounds.dispose();
    super.dispose();
  }

  void _startRound() {
    _end = DateTime.now().add(Duration(seconds: _round.seconds));
    _left = _round.seconds;
    _over = false;
    _busy = false;
    _message = '';
    _photo = null;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _end.difference(DateTime.now()).inSeconds;
      setState(() => _left = left > 0 ? left : 0);
      if (left <= 0 && !_busy) _finish('Time is up!');
    });
  }

  void _finish(String message) {
    _timer?.cancel();
    setState(() {
      _over = true;
      _message = message;
    });
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (!status.isGranted) {
      setState(() => _message = 'Camera permission is needed.');
      if (status.isPermanentlyDenied) await openAppSettings();
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null || !mounted || _over) return;

    setState(() {
      _photo = File(picked.path);
      _busy = true;
      _message = 'Checking...';
    });

    try {
      final correct = await checkPhoto(picked.path);
      if (!mounted) return;
      if (correct) {
        _score += _round.points;
        _finish('You won the room! +${_round.points}');
        await _sounds.playSuccess();
      } else {
        setState(() => _message = 'Wrong. Wait 3 seconds...');
        await _sounds.playError();
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) setState(() => _message = 'Try again!');
      }
    } catch (e) {
      if (mounted) setState(() => _message = 'Something went wrong.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == widget.rounds.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('Room ${_index + 1}  •  $_score pts')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('$_left s', style: Theme.of(context).textTheme.displaySmall),
            Text(_round.prompt,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            Expanded(
              child: Center(
                child: _photo == null
                    ? const Icon(Icons.camera_alt, size: 80)
                    : Image.file(_photo!),
              ),
            ),
            Text(_message),
            const SizedBox(height: 12),
            if (_over)
              FilledButton(
                onPressed: last
                    ? null
                    : () => setState(() {
                  _index++;
                  _startRound();
                }),
                child: Text(last ? 'Game over: $_score pts' : 'Next room'),
              )
            else
              FilledButton(
                onPressed: _busy ? null : _takePhoto,
                child: const Text('Take photo'),
              ),
          ],
        ),
      ),
    );
  }
}