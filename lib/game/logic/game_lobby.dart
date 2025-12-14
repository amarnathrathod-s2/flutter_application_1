import 'package:flutter/material.dart';

class GameLobby extends StatelessWidget {
  final String playerId;

  const GameLobby({Key? key, required this.playerId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Lobby')),
      body: Center(
        child: Text('Game Lobby for player: $playerId'),
      ),
    );
  }
}
