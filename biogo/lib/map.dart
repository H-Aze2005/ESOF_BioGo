import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'utils.dart';
import 'dart:math';

class PlantSpecie {
  String commonName = "";
  String scientificName = "";
  PlantSpecie(String c, String s) {
    this.commonName = c;
    this.scientificName = s;
  }
}

class PlantFinding {
  LatLng location = LatLng(0, 0);
  String image = "";
  PlantFinding(LatLng l, String i) {
    this.location = l;
    this.image = i;
  }
}

class MapPage extends StatefulWidget {
  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final TextEditingController _usernameController = TextEditingController();
  Map<PlantSpecie, List<PlantFinding>> _plantFindings = {};
  List<Marker> _markers = [];
  Marker _selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));

  @override
  void initState() {
    super.initState();
    _fetchPins('');
    _fetchPins('').then((_) => _createMarkers());
  }

  void _createMarkers() {
    print('Creating markers');
    setState(() {
      _markers.clear();
      for (var entry in _plantFindings.entries) {
        for (var pFindingInfo in entry.value) {
          _markers.add(buildMarker(context, pFindingInfo, entry.key));
        }
      }
      _markers.add(_selectedDisplay);
    });
  }

  Future<void> _fetchPins(String username) async {
    var uid;
    _plantFindings.clear();
    _selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));
    print('Fetching for username $username');
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('user is null');
      return;
    }
    if (username.isEmpty) {
      uid = user.uid;
    } else {
      final usernameQuery =
          await FirebaseFirestore.instance
              .collection('users')
              .where('username', isEqualTo: username)
              .get();
      if (usernameQuery.docs.isNotEmpty) {
        uid = usernameQuery.docs.first['uid'];
      }
    }
    print('uid: $uid');
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('plantFindings')
              .where('userId', isEqualTo: uid)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        print('Got here');
        Map<PlantSpecie, List<PlantFinding>> plantFindings = {};
        for (var finding in querySnapshot.docs) {
          final findingData = finding.data();
          double latitude = 1, longitude = 1;
          var LatLngStr = findingData['Location'];
          if (findingData['Location'] != null) {
            List<String> LatLngList = LatLngStr.split(' ');
            latitude = double.tryParse(LatLngList[0]) ?? 5.0;
            longitude = double.tryParse(LatLngList[1]) ?? 5.0;
            print('is null');
          } else {
            Random random = Random();
            longitude = random.nextDouble() * 10;
            latitude = random.nextDouble() * 10;
          }
          PlantFinding pFindingInfo = PlantFinding(
            LatLng(latitude, longitude),
            findingData['imageUrl'] ?? '',
          );

          final speciesId = findingData['plantSpeciesId'];
          final speciesDoc =
              await FirebaseFirestore.instance
                  .collection('plantSpecies')
                  .doc(speciesId)
                  .get();
          if (speciesDoc.exists) {
            print('Exists');
            final speciesData = speciesDoc.data();
            PlantSpecie plantSpecie = PlantSpecie(
              speciesData?['commonName'],
              speciesData?['scientificName'],
            );
            plantFindings.putIfAbsent(plantSpecie, () => []);
            plantFindings[plantSpecie]?.add(pFindingInfo);
          }
        }
        setState(() {
          _plantFindings = plantFindings;
        });

        final size = _plantFindings.length;
        print("Found $size plantFindings");
      }
    } catch (e) {
      print(e.toString());
      print("Failed query");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /*Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: () {
                  String username = _usernameController.text.trim();
                  _fetchPins(username);
                },
                child: Text(
                  'Search',
                  style: TextStyle(fontSize: 24, color: Colors.grey),
                ),
              ),
            ],
          ),*/
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(41.1579, -8.6291), // Porto, Portugal
              initialZoom: 11,
              minZoom: 0,
              maxZoom: 7.2,
              interactionOptions: const InteractionOptions(
                flags: ~InteractiveFlag.doubleTapZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
                userAgentPackageName: 'dev.fleaflet.flutter_map.example',
              ),
              MarkerLayer(markers: _markers),
            ],
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 160,
            child: TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Colors.white, width: 2.0),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Colors.white, width: 2.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.0),
                  borderSide: BorderSide(color: Colors.white, width: 2.0),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 45,
            left: 300,
            right: 30,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF307BDD), // Blue
                    Color(0xFF5FBF00),
                  ],
                ),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: TextButton(
                onPressed: () async {
                  String username = _usernameController.text.trim();
                  await _fetchPins(username);
                  print("Done pins");
                  _createMarkers();
                  print(_markers.length);
                },

                child: Text(
                  'Search',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _createOnSelection(
    PlantFinding plantFindingInfo,
    PlantSpecie plantSpecie,
  ) {
    setState(() {
      _markers.remove(_selectedDisplay);
      _selectedDisplay = Marker(
        width: 200,
        height: 70,
        point: plantFindingInfo.location,
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30.0),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Row(
            children: [
              ClipOval(
                child:
                    plantFindingInfo.image != ''
                        ? Image.network(
                          plantFindingInfo.image,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        )
                        : Container(
                          color: Colors.green.shade200,
                          width: 50,
                          height: 50,
                          child: Center(
                            child: Icon(
                              Icons.image,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  Text(
                    plantSpecie.commonName,
                    style: TextStyle(fontSize: 16, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    plantSpecie.scientificName,
                    style: TextStyle(fontSize: 12, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      _markers.add(_selectedDisplay);
    });
  }

  Marker buildMarker(
    BuildContext context,
    PlantFinding plantFindingInfo,
    PlantSpecie specie,
  ) {
    return Marker(
      point: plantFindingInfo.location,
      width: 12,
      height: 12,
      rotate: false,
      child: GestureDetector(
        onTap: () async {
          final commonName = specie.commonName;
          final scientificName = specie.scientificName;
          print('$commonName pin was tapped');
          final latitude = plantFindingInfo.location.latitude;
          final longitude = plantFindingInfo.location.longitude;
          Utils.printMessage(
            context,
            'user pressed $scientificName on $latitude, $longitude',
            Colors.green,
          );
          _createOnSelection(plantFindingInfo, specie);
        },
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
          child: Icon(Icons.album, size: 10, color: Colors.green),
        ),
      ),
    );
  }
}
