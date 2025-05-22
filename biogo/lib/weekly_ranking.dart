import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class WeeklyRankingPage extends StatefulWidget {
  final bool darkMode;

  const WeeklyRankingPage({super.key, required this.darkMode});

  @override
  WeeklyRankingPageState createState() => WeeklyRankingPageState();
}

class WeeklyRankingPageState extends State<WeeklyRankingPage> {
  final int _pageSize = 5; // Number of players per page
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _hasMore = true;
  final List<Player> _players = [];
  Player? _currentUser;
  int? _currentUserPlacement;

  @override
  void initState() {
    super.initState();
    _fetchPlayers();
    _fetchCurrentUser();
  }

    @override
  void didUpdateWidget(covariant WeeklyRankingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _players.clear();
      _lastDocument = null;
      _hasMore = true;
    });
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

      // Get avatar URL
      final avatarId = userData['avatarId'];
      String? avatarUrl;

      if (avatarId != null) {
        final avatarQuery = await FirebaseFirestore.instance
            .collection('avatars')
            .where('id', isEqualTo: avatarId)
            .limit(1)
            .get();

        if (avatarQuery.docs.isNotEmpty) {
          avatarUrl = avatarQuery.docs.first.data()['url'];
        }
      }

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
          avatarUrl: avatarUrl,
        );

        _currentUserPlacement = placement;
      });
    } catch (e) {
      debugPrint("Error fetching current user: $e");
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

        return await _buildPlayerFromUserData(userId, userData, speciesCount);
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

  Future<Player> _buildPlayerFromUserData(String userId, Map<String, dynamic> userData, int speciesCount) async {
    String? avatarUrl;

    final avatarId = userData['avatarId'];
    if (avatarId != null) {
      final avatarQuery = await FirebaseFirestore.instance
          .collection('avatars')
          .where('id', isEqualTo: avatarId)
          .limit(1)
          .get();

      if (avatarQuery.docs.isNotEmpty) {
        avatarUrl = avatarQuery.docs.first.data()['url'];
      }
    }

    return Player(
      name: userData['username'] ?? 'Unknown',
      species: speciesCount,
      points: userData['weeklyPoints'] ?? 0,
      avatarUrl: avatarUrl,
    );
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
              
              // Current user card
              if (_currentUser != null && _currentUserPlacement != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.darkMode
                          ? const Color.fromRGBO(32, 30, 80, 1.0)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(width: 2.0, color: Color.fromARGB(255, 48, 123, 221)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(80, 48, 123, 221),
                          blurRadius: 20,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_currentUserPlacement',
                            style: GoogleFonts.montserrat(
                              fontSize: 26.0,
                              fontWeight: FontWeight.bold,
                              color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
                            ),
                          ),
                          SizedBox(width: 10),
                          CircleAvatar(
                            backgroundColor: Color(0xffaceca1),
                            radius: 24.0,
                            backgroundImage: (_currentUser != null && _currentUser!.avatarUrl != null)
                                ? NetworkImage(_currentUser!.avatarUrl!)
                                : null,
                            child: (_currentUser == null || _currentUser!.avatarUrl == null)
                                ? Text(_currentUser?.name[0] ?? '?')
                                : null,
                          ),
                        ],
                      ),
                      title: Text(
                        _currentUser?.name ?? 'Unknown',
                        style: GoogleFonts.montserrat(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
                        ),
                      ),
                      subtitle: Text(
                        'Species: ${_currentUser?.species ?? 0}',
                        style: GoogleFonts.montserrat(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                          color: widget.darkMode ? const Color.fromARGB(255, 192, 192, 192) : const Color.fromARGB(255, 131, 131, 131)
                        ),
                      ),
                      trailing: Text(
                        '${_currentUser?.points ?? 0} pts',
                        style: GoogleFonts.montserrat(
                          fontSize: 22.0,
                          fontWeight: FontWeight.w600,
                          color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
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
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: widget.darkMode
                                ? const Color.fromRGBO(32, 30, 80, 1.0)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: player.name == _currentUser?.name ? Border.all(width: 2.0, color: Color.fromARGB(255, 48, 123, 221)) : null,
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(80, 48, 123, 221),
                                blurRadius: 10,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 26.0,
                                    fontWeight: FontWeight.bold,
                                    color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
                                  ),
                                ),
                                SizedBox(width: 15),
                                CircleAvatar(
                                  backgroundColor: Color(0xffaceca1),
                                  radius: 24.0,
                                  backgroundImage: player.avatarUrl != null
                                      ? NetworkImage(player.avatarUrl!)
                                      : null,
                                  child: player.avatarUrl == null
                                      ? Text(player.name[0])
                                      : null,
                                ),
                              ],
                            ),
                            title: Text(
                              player.name,
                              style: GoogleFonts.montserrat(
                                fontSize: 18.0,
                                fontWeight: FontWeight.w700,
                                color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
                              ),
                            ),
                            subtitle: Text(
                              'Species: ${player.species}${index < 3 ? ' • Points: ${player.points}' : ''}',
                              style: GoogleFonts.montserrat(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w500,
                                color: widget.darkMode ? const Color.fromARGB(255, 192, 192, 192) : const Color.fromARGB(255, 131, 131, 131)
                              ),
                            ),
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
                                    style: GoogleFonts.montserrat(
                                      fontSize: 22.0,
                                      fontWeight: FontWeight.w600,
                                      color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)
                                    ),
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
  final String? avatarUrl;

  Player({
    required this.name,
    required this.species,
    required this.points,
    this.avatarUrl,
  });
}