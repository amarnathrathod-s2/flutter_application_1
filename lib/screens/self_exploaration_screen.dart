import 'package:flutter/material.dart';

class SelfExplorationScreen extends StatelessWidget {
  final String playerId;
  const SelfExplorationScreen({Key? key, required this.playerId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Self Exploration')),
      body: Center(child: Text('Self exploration for $playerId')),
    );
  }
}
