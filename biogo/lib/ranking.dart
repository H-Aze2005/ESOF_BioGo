import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RankingPage extends StatelessWidget {

  const RankingPage({super.key});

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
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('points', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No players found.'));
                }

                final players = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Player(
                    name: data['username'] ?? 'Unknown',
                    captures: data['species'] ?? 0,
                    points: data['points'] ?? 0,
                  );
                }).toList();

                return PlayerList(players: players);
              },
            ),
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
