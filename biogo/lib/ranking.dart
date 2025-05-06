import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RankingPage extends StatefulWidget {
  final bool darkMode;

  const RankingPage({super.key, required this.darkMode});

  @override
  _RankingPageState createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
            ),
          ),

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

                final users = snapshot.data!.docs;

                return FutureBuilder<List<Player>>(
                  future: Future.wait(users.map((userDoc) async {
                    final userData = userDoc.data() as Map<String, dynamic>;
                    final userId = userDoc.id;

                    // Fetch the species map from plantUserFindings
                    final plantUserFindingsDoc = await FirebaseFirestore.instance
                        .collection('plantUserFindings')
                        .doc(userId)
                        .get();

                    final speciesMap = plantUserFindingsDoc.data()?['species'] as Map<String, dynamic>? ?? {};
                    final speciesCount = speciesMap.length;

                    return Player(
                      name: userData['username'] ?? 'Unknown',
                      species: speciesCount,
                      points: userData['points'] ?? 0,
                    );
                  }).toList()),
                  builder: (context, futureSnapshot) {
                    if (futureSnapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (!futureSnapshot.hasData || futureSnapshot.data!.isEmpty) {
                      return Center(child: Text('No players found.'));
                    }

                    final players = futureSnapshot.data!;
                    return PlayerList(players: players);
                  },
                );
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
  final int species;
  final int points;

  Player({
    required this.name,
    required this.species,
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
                  backgroundColor: Color.fromRGBO((player.name.length*23) % 255, (player.points*29) % 255, (player.species*19) % 255, 1),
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
            subtitle: Text('Species: ${player.species}${index < 3 ? ' • Points: ${player.points}' : ''}'),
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
