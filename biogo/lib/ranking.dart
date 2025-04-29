import 'package:flutter/material.dart';

class RankingPage extends StatelessWidget {
  final List<Player> players = [
    Player(name: 'Alice', captures: 3, points: 120),
    Player(name: 'Bob', captures: 5, points: 200),
    Player(name: 'Charlie', captures: 1, points: 30),
    Player(name: 'Diana', captures: 4, points: 150),
    Player(name: 'Eduardo', captures: 2, points: 90),
  ];

  RankingPage({super.key}) {
    players.sort((a,b) => b.points.compareTo(a.points));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background blob
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset(
              'public/blob.png',
            ),
          ),

          // Top bar with App title and icons
          Positioned(
            top: 35,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'BioGO',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A4B),
                  ),
                )
              ],
            ),
          ),

          // List of players
          Padding(
              padding: const EdgeInsets.only(top: 70),
              child: PlayerList(players: players),
          ),

        ],
      )
    );
  }
}

class Player {
  final String name;
  final int captures;
  final int points;

  Player({
    required this.name,
    required this.captures,
    required this.points,
  });
}

class PlayerList extends StatelessWidget {
  final List<Player> players;

  const PlayerList({super.key, required this.players});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: players.length,
      itemBuilder: (context, index) {
        final player = players[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
          color: Color.fromRGBO(200, 200, 200, 0.4),
          shadowColor: Colors.transparent,
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${index+1}',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 15),
                CircleAvatar(
                  backgroundColor: Color.fromRGBO((player.name.length*23) % 255, (player.points*29) % 255, (player.captures*19) % 255, 1),
                  child: Text(player.name[0]),
                ),
              ],
            ),
            title: Text(
              player.name,
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text('Captures: ${player.captures}${index < 3 ? ' • Points: ${player.points}' : ''}'),
            trailing: index < 3
              ? Container(
                decoration: BoxDecoration(
                  // color: Color.fromRGBO(0, 0, 0, 1),
                  color: switch (index) {
                    0 => Color.fromRGBO(255, 231, 14, 1),
                    1 => Color.fromRGBO(192, 192, 192, 1),
                    2 => Color.fromRGBO(255, 134, 66, 1),
                    _ => throw Error()
                  },
                  shape: BoxShape.circle,
                ),
                child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 2.5, horizontal: 2.5),
                  child: Icon(
                    Icons.stars_rounded,
                    color: switch (index) {
                      0 => Color.fromRGBO(255, 199, 0, 1),
                      1 => Color.fromRGBO(131, 131, 131, 1),
                      2 => Color.fromRGBO(211, 63, 0, 1),
                      _ => throw Error()
                    },
                    size: 40,
                  )
                )
              ) : Text(
                '${player.points} pts',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ),
        );
      },
    );
  }
}
