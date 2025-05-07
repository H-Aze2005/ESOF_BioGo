import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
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
  final bool darkMode;

  const MapPage({super.key, required this.darkMode});

  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final TextEditingController _usernameController = TextEditingController();
  Map<PlantSpecie, List<PlantFinding>> _plantFindings = {};
  final List<Marker> _markers = [];
  Marker _selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));
  Marker _positionMarker = Marker(point: LatLng(0, 0), child: Text(''));
  double _currentZoom = 0.0;
  final double _thresholdZoom = 14.0;
  double _lastZoom = 0.0;
  LatLng? _currentPosition = null;
  final FocusNode _focusNode = FocusNode();

  final Location _locationController = new Location();
  @override
  void initState() {
    super.initState();
    _getLocationUpdates().then((_) => _buildPositionMarker());
    _fetchPins('');
    _fetchPins('').then((_) => _createMarkers());
    _focusNode.addListener(() {
      setState(() {}); // Rebuild to reflect focus changes
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _createMarkers() {
    bool addLater = false;
    setState(() {
      if (_markers.contains(_selectedDisplay)) {
        addLater = true;
      }
      _markers.clear();
      _markers.add(_positionMarker);
      for (var entry in _plantFindings.entries) {
        for (var pFindingInfo in entry.value) {
          _markers.add(
            buildMarker(
              context,
              pFindingInfo,
              entry.key,
              _currentZoom,
              _thresholdZoom,
            ),
          );
        }
      }
      if (addLater) {
        _markers.add(_selectedDisplay);
      }
    });
  }

  Future<void> _fetchPins(String username) async {
    var uid;
    _plantFindings.clear();
    _selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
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
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('plantFindings')
              .where('userId', isEqualTo: uid)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        Map<PlantSpecie, List<PlantFinding>> plantFindings = {};
        for (var finding in querySnapshot.docs) {
          final findingData = finding.data();
          double latitude = 1, longitude = 1;
          try {
            if (findingData['location'] != null) {
              GeoPoint geoPoint = findingData['location'];
              latitude = geoPoint.latitude;
              longitude = geoPoint.longitude;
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
              final speciesData = speciesDoc.data();
              PlantSpecie plantSpecie = PlantSpecie(
                speciesData?['commonName'],
                speciesData?['scientificName'],
              );
              plantFindings.putIfAbsent(plantSpecie, () => []);
              plantFindings[plantSpecie]?.add(pFindingInfo);
            }
          } catch (e) {
            //failed inside query for plant finding
          }
        }

        setState(() {
          _plantFindings = plantFindings;
        });
      }
    } catch (e) {
      //failed initial query for user
    }
  }

  Widget _darkModeTileBuilder(
      BuildContext context,
      Widget tileWidget,
      TileImage tile,
      ) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.2126, -0.7152, -0.0722, 0, 255, // Red channel
        -0.2126, -0.7152, -0.0722, 0, 255, // Green channel
        -0.2126, -0.7152, -0.0722, 0, 255, // Blue channel
        0,       0,       0,       1, 0,   // Alpha channel
      ]),
      child: tileWidget,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(41.1579, -8.6291), // Porto, Portugal
              initialZoom: 12,
              minZoom: 2,
              maxZoom: 16,
              interactionOptions: const InteractionOptions(
                flags: ~InteractiveFlag.doubleTapZoom,
              ),
              onPositionChanged: (position, _) {
                setState(() {
                  _lastZoom = _currentZoom;
                  _currentZoom = position.zoom;
                  if (_lastZoom <= _thresholdZoom !=
                      _currentZoom <= _thresholdZoom) {
                    _createMarkers();
                  }
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
                userAgentPackageName: 'dev.fleaflet.flutter_map.example',
                tileBuilder: widget.darkMode ? _darkModeTileBuilder : null,
              ),
              MarkerLayer(markers: _markers, rotate: true),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 32.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      focusNode: _focusNode,
                      controller: _usernameController,
                      onSubmitted: (value) async {
                        await _fetchPins(value.trim());
                        _createMarkers();
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        filled: true,
                        fillColor: widget.darkMode ? Color.fromRGBO(32,30,80, isFocused ? 1 : 0.8) : Color.fromRGBO(255,255,255, isFocused ? 1 : 0.8),
                        hintStyle: widget.darkMode ? TextStyle(color: Colors.grey[500]) : null,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: widget.darkMode ? Icon(Icons.search, color: Colors.grey[500]) : Icon(Icons.search),
                      ),
                      style: widget.darkMode ? TextStyle(color: Colors.white) : null,
                    ),
                  ),
                ],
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
        width:
            max(
              plantSpecie.commonName.length * 14,
              plantSpecie.scientificName.length * 10,
            ) +
            30,
        height: 70,
        point: plantFindingInfo.location,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _markers.remove(_selectedDisplay);
            });
          },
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      plantSpecie.scientificName,
                      style: TextStyle(fontSize: 12, color: Colors.black),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      _markers.add(_selectedDisplay);
    });
  }

  Marker buildMarker(
    BuildContext context,
    PlantFinding plantFindingInfo,
    PlantSpecie plantSpecieInfo,
    double currentZoom,
    double zoomThreshold,
  ) {
    return buildZoomAwareMarker(
      currentZoom: currentZoom,
      zoomThreshold: zoomThreshold,
      plantFindingInfo: plantFindingInfo,
      plantSpecieInfo: plantSpecieInfo,
    );
  }

  void _buildPositionMarker() {
    setState(() {
      if (_currentPosition != null) {
        _positionMarker = Marker(
          width: 12,
          height: 12,
          rotate: true,
          point: _currentPosition!,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.album, size: 12, color: Colors.white),
          ),
        );
      } else {
        _positionMarker = Marker(point: LatLng(0, 0), child: Text(''));
      }
    });
  }

  Marker buildZoomAwareMarker({
    required double currentZoom,
    required double zoomThreshold,
    required PlantFinding plantFindingInfo,
    required PlantSpecie plantSpecieInfo,
  }) {
    bool showDetailed = currentZoom >= zoomThreshold;
    return Marker(
      point: plantFindingInfo.location,
      width: showDetailed ? 70 : 12,
      height: showDetailed ? 70 : 12,
      rotate: true,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _createOnSelection(plantFindingInfo, plantSpecieInfo);
          });
        },
        child:
            showDetailed
                ? Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.0),
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: ClipOval(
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
                )
                : DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.album, size: 10, color: Colors.white),
                ),
      ),
    );
  }

  Future<void> _getLocationUpdates() async {
    bool serviceEnabled = await _locationController.serviceEnabled();
    if (serviceEnabled) {
      serviceEnabled = await _locationController.requestService();
    } else {
      print('No service.');
      return;
    }
    PermissionStatus permissionGranted =
        await _locationController.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _locationController.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        print('No permission.');
        return;
      }
    }
    _locationController.onLocationChanged.listen((
      LocationData currentLocation,
    ) {
      if (currentLocation.latitude != null &&
          currentLocation.longitude != null) {
        setState(() {
          _currentPosition = LatLng(
            currentLocation.latitude!,
            currentLocation.longitude!,
          );
          _markers.remove(_positionMarker);
          _buildPositionMarker();
          _markers.insert(0, _positionMarker);
        });
        print(_currentPosition);
      }
    });
  }
}
