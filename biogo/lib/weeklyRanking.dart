import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tags.dart';
import 'ranking.dart';

class WeeklyRankingPage extends StatefulWidget {
  final bool darkMode;

  const WeeklyRankingPage({super.key, required this.darkMode});

  @override
  _WeeklyRankingPageState createState() => _WeeklyRankingPageState();
}

class _WeeklyRankingPageState extends State<WeeklyRankingPage> {
  final int _pageSize = 5; // Number of players per page
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _hasMore = true;
  List<Player> _players = [];
  Player? _currentUser;
  int? _currentUserPlacement;

  @override
  void initState() {
    super.initState();
    _fetchPlayers();
    _fetchCurrentUser();
  }

  Future<void> _fetchCurrentUser() async {
    try {
      // Replace 'currentUserId' with the actual logic to get the logged-in user's ID
      final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? ''; // Fetch the logged-in user's ID
      if (currentUserId.isEmpty) {
        throw Exception("No user is currently logged in.");
      }

      // Fetch user data from Firestore
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUserId).get();
      final userData = userDoc.data() as Map<String, dynamic>;

      // Fetch species count from plantUserFindings
      final plantUserFindingsDoc = await FirebaseFirestore.instance
          .collection('plantUserFindings')
          .doc(currentUserId)
          .get();

      final speciesMap = plantUserFindingsDoc.data()?['species'] as Map<String, dynamic>? ?? {};
      final speciesCount = speciesMap.length;

      // Calculate placement (optional, based on ranking logic)
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('weeklyPoints', descending: true)
          .get();

      final placement = querySnapshot.docs.indexWhere((doc) => doc.id == currentUserId) + 1;

      setState(() {
        _currentUser = Player(
          name: userData['username'] ?? 'Unknown',
          species: speciesCount,
          points: userData['weeklyPoints'] ?? 0, // Use weeklyPoints here
        );
        _currentUserPlacement = placement;
      });
    } catch (e) {
      print("Error fetching current user: $e");
    }
  }

  Future<void> _fetchPlayers() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    Query query = FirebaseFirestore.instance
        .collection('users')
        .orderBy('weeklyPoints', descending: true)
        .limit(_pageSize);

    if (_lastDocument != null) {
      query = query.startAfterDocument(_lastDocument!);
    }

    final snapshot = await query.get();

    if (snapshot.docs.isNotEmpty) {
      final newPlayers = await Future.wait(snapshot.docs.map((userDoc) async {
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
          points: userData['weeklyPoints'] ?? 0,
        );
      }).toList());

      setState(() {
        _players.addAll(newPlayers);
        _lastDocument = snapshot.docs.last;
        _hasMore = newPlayers.length == _pageSize;
      });
    } else {
      setState(() {
        _hasMore = false;
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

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
          Column(
            children: [
              const SizedBox(height: 32), // Adds space at the top
              Hero(
                tag: Tags.rankings,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RankingPage(darkMode: widget.darkMode,),
                              ),
                            );
                          },
                          child: Text(
                            'All Time',
                            style: TextStyle(
                              fontSize: 24,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            'Weekly',
                            style: TextStyle(
                              fontSize: 24,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.45,
                          height: 4,
                          color: Colors.transparent,
                        ),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.3,
                          height: 4,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20), // Adds space between the row and the current user card

              // Current user card
              if (_currentUser != null && _currentUserPlacement != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Card(
                    elevation: 4,
                    color: Color.fromRGBO(117, 117, 117, 0.2),
                    shadowColor: Colors.transparent,
                    child: ListTile(
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_currentUserPlacement',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 15),
                          CircleAvatar(
                            backgroundColor: Color(0xffaceca1),
                            child: Text(_currentUser?.name[0] ?? '?'),
                          ),
                        ],
                      ),
                      title: Text(
                        _currentUser?.name ?? 'Unknown',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text('Species: ${_currentUser?.species ?? 0} • Points: ${_currentUser?.points ?? 0}'),
                      trailing: Text(
                        '${_currentUser?.points ?? 0} pts',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

              // Player list
              SizedBox(
                height: 8 * 70.0, // Each ListTile has an approximate height of 72. Adjust if needed.
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollNotification) {
                    if (scrollNotification is ScrollEndNotification &&
                        scrollNotification.metrics.pixels == scrollNotification.metrics.maxScrollExtent) {
                      _fetchPlayers();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    itemCount: _players.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _players.length) {
                        return Center(child: CircularProgressIndicator());
                      }

                      final player = _players[index];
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
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 15),
                              CircleAvatar(
                                backgroundColor: Color(0xffaceca1),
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
                                      )),
                                )
                              : Text(
                                  '${player.points} pts',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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