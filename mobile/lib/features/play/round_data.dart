import 'dart:math';

class RoundData {
  const RoundData(this.prompt, this.points, [this.seconds = 60]);
  final String prompt;
  final int points;
  final int seconds;
}

const colorRounds = [
  RoundData('Find something RED', 10),
  RoundData('Find something BLUE', 15),
  RoundData('Find something GREEN', 20),
  RoundData('Find something YELLOW', 25),
  RoundData('Treasure room: find something RED', 30, 120),
];

const riddleRounds = [
  RoundData('I have hands but cannot clap.', 10),
  RoundData('I have legs but I never walk.', 15),
  RoundData('I have pages but I am not a website.', 20),
  RoundData('I have bristles and meet your teeth daily.', 25),
  RoundData('I have two blades and love paper.', 30, 120),
];

// FAKE server: replace when the real route is ready
Future<bool> checkPhoto(String path) async {
  await Future.delayed(const Duration(seconds: 2));
  return Random().nextBool();
}