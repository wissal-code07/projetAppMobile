import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Caméra',
      owner: 'M3',
    );
  }
}
