import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'dart:math';
import 'widgets/plant_page.dart';

class PlantSpecie {
  String commonName = "";
  String scientificName = "";
  PlantSpecie(String c, String s) {
    commonName = c;
    scientificName = s;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlantSpecie &&
          runtimeType == other.runtimeType &&
          commonName == other.commonName &&
          scientificName == other.scientificName;

  @override
  int get hashCode => commonName.hashCode ^ scientificName.hashCode;
}

class PlantFinding {
  LatLng location = LatLng(0, 0);
  String image = "";
  PlantFinding(LatLng l, String i) {
    location = l;
    image = i;
  }
}

class Cluster {
  static int amountForColor = 200;
  static double size = 73.5;
  static int worldPerimeter = 40075;
  static double minimumSizePx = 5;
  static int minValueForDisplayCluster = 10;

  LatLng location = LatLng(0, 0);
  int quantity = 0;
  Cluster(this.location, this.quantity);

  Color getColor() {
    return Color.fromARGB(
      100 + (min(1, quantity / amountForColor) * 25).round(),
      75,
      100 + (min(1, quantity / amountForColor) * 100).round(),
      0,
    );
  }

  double getSize(double worldWidthPx) {
    return size * (worldWidthPx / worldPerimeter);
  }
}

class MapFetcher {
  FirebaseFirestore firestoreInstance;
  Map<PlantSpecie, List<PlantFinding>> _plantFindings = {};
  Map<PlantSpecie, List<PlantFinding>> _findingsInsideClusters = {};
  List<Cluster> _clusters = [];
  String _username = '';
  String _uid;

  MapFetcher(this._username, this._uid, this.firestoreInstance);

  void setUsername(String newUsername) {
    this._username = newUsername;
  }

  String getUsername() {
    return this._username;
  }

  Map<PlantSpecie, List<PlantFinding>> getPlantFindings() {
    return _plantFindings;
  }

  Map<PlantSpecie, List<PlantFinding>> getFindingsInsideClusters() {
    return _findingsInsideClusters;
  }

  List<Cluster> getClusters() {
    return _clusters;
  }

  Future<void> fetch(
    LatLngBounds rawBounds,
    LatLng cameraCenter,
    double currentZoom,
    double thresholdZoomForPins,
  ) async {
    dynamic uid;
    LatLngBounds bounds = rawBounds;
    if (rawBounds.north - rawBounds.south > 20) {
      double latCenter = cameraCenter.latitude;
      bounds.north = latCenter + 20;
      bounds.south = latCenter - 20;
    }
    if (rawBounds.east - rawBounds.west > 20) {
      double lngCenter = cameraCenter.longitude;
      bounds.east = lngCenter + 20;
      bounds.west = lngCenter - 20;
    }
    //_selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));
    if (_username.isEmpty) {
      uid = _uid;
    } else {
      final usernameQuery =
          await firestoreInstance
              .collection('users')
              .where('username', isEqualTo: _username)
              .get();
      if (usernameQuery.docs.isNotEmpty) {
        uid = usernameQuery.docs.first['uid'];
      }
    }

    if (currentZoom < thresholdZoomForPins) {
      await fetchClusters(uid, bounds);
    } else {
      await fetchPins(uid, bounds);
    }
  }

  Future<void> fetchClusters(String uid, LatLngBounds bounds) async {
    Map<PlantSpecie, List<PlantFinding>> findingsInsideClusters = {};
    try {
      final querySnapshot =
          await firestoreInstance
              .collection('plantFindingClusters')
              .where('userId', isEqualTo: uid)
              .where('lat', isGreaterThan: bounds.south)
              .where('lat', isLessThan: bounds.north)
              .where('lng', isGreaterThan: bounds.west)
              .where('lng', isLessThan: bounds.east)
              .get();
      if (querySnapshot.docs.isNotEmpty) {
        List<Cluster> clusters = [];
        for (var cluster in querySnapshot.docs) {
          final clusterData = cluster.data();
          final amount = clusterData['amount'];
          final LatLng location = LatLng(
            clusterData['lat'].toDouble(),
            clusterData['lng'].toDouble(),
          );

          if (amount >= Cluster.minValueForDisplayCluster) {
            clusters.add(Cluster(location, amount));
          } else {
            final corner1 = LatLng(
              location.latitude - 0.25,
              location.longitude - 0.25,
            );
            final corner2 = LatLng(
              location.latitude + 0.25,
              location.longitude + 0.25,
            );
            final clusterBounds = LatLngBounds(corner1, corner2);
            await fetchPinsToData(uid, clusterBounds, findingsInsideClusters);
          }
        }
        _clusters = clusters;
        _findingsInsideClusters = findingsInsideClusters;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> fetchPins(String uid, LatLngBounds bounds) async {
    Map<PlantSpecie, List<PlantFinding>> plantFindings = {};
    await fetchPinsToData(uid, bounds, plantFindings);
    _plantFindings = plantFindings;
  }

  Future<void> fetchPinsToData(
    String uid,
    LatLngBounds bounds,
    Map<PlantSpecie, List<PlantFinding>> plantFindings,
  ) async {
    try {
      final querySnapshot =
          await firestoreInstance
              .collection('plantFindings')
              .where('userId', isEqualTo: uid)
              .where('lat', isGreaterThanOrEqualTo: bounds.south)
              .where('lat', isLessThan: bounds.north)
              .where('lng', isGreaterThanOrEqualTo: bounds.west)
              .where('lng', isLessThan: bounds.east)
              .get();
      if (querySnapshot.docs.isNotEmpty) {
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
                await firestoreInstance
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
      } else {
        debugPrint('EMPTY');
      }
    } catch (e) {
      //failed initial query for user
    }
  }
}

class MapPage extends StatefulWidget {
  final bool darkMode;

  const MapPage({super.key, required this.darkMode});

  @override
  MapPageState createState() => MapPageState();
}

class MapPageState extends State<MapPage> {
  final TextEditingController _usernameController = TextEditingController();
  MapFetcher fetcher = MapFetcher(
    '',
    FirebaseAuth.instance.currentUser == null
        ? ''
        : FirebaseAuth.instance.currentUser!.uid,
    FirebaseFirestore.instance,
  );
  List<Marker> _markers = [];
  final MapController _mapController = MapController();
  Marker _selectedDisplay = Marker(point: LatLng(0, 0), child: Text(''));
  Marker _positionMarker = Marker(point: LatLng(0, 0), child: Text(''));
  double _currentZoom = 0.0;
  static final double _thresholdZoomForThumbnail = 17.0;
  static final double _thresholdZoomForPins = 10.5;
  double _lastZoom = 0.0;
  LatLng? _currentPosition;
  final FocusNode _focusNode = FocusNode();
  bool _canFetch = true;
  bool _canFetchRelease = true;

  final Location _locationController = Location();
  @override
  void initState() {
    super.initState();
    _getLocationUpdates().then((_) => _buildPositionMarker());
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

  void _createClusters() {
    final clusters = fetcher.getClusters();
    final findingsInsideClusters = fetcher.getFindingsInsideClusters();
    bool addSelected = false;
    if (_markers.contains(_selectedDisplay)) {
      addSelected = true;
    }
    List<Marker> markers = [];
    markers.add(_positionMarker);
    for (var cluster in clusters) {
      markers.add(buildClusterMarker(cluster));
    }
    for (var entry in findingsInsideClusters.entries) {
      for (var pFindingInfo in entry.value) {
        markers.add(
          buildMarker(
            context,
            pFindingInfo,
            entry.key,
            _currentZoom,
            _thresholdZoomForThumbnail,
          ),
        );
      }
    }
    if (addSelected) {
      markers.add(_selectedDisplay);
    }
    setState(() {
      _markers = markers;
    });
  }

  Future<void> _fetch(String username) async {
    fetcher.setUsername(username);
    fetcher.fetch(
      _mapController.camera.visibleBounds,
      _mapController.camera.center,
      _currentZoom,
      _thresholdZoomForPins,
    );
  }

  void _createPins() {
    if (_currentZoom < _thresholdZoomForPins) {
      _createClusters();
    } else {
      _createMarkers();
    }
  }

  void _createMarkers() {
    final plantFindings = fetcher.getPlantFindings();
    bool addLater = false;
    if (_markers.contains(_selectedDisplay)) {
      addLater = true;
    }
    List<Marker> markers = [];
    markers.add(_positionMarker);
    for (var entry in plantFindings.entries) {
      for (var pFindingInfo in entry.value) {
        markers.add(
          buildMarker(
            context,
            pFindingInfo,
            entry.key,
            _currentZoom,
            _thresholdZoomForThumbnail,
          ),
        );
      }
    }
    if (addLater) {
      markers.add(_selectedDisplay);
    }
    setState(() {
      _markers = markers;
    });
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
        0, 0, 0, 1, 0, // Alpha channel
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
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(41.1579, -8.6291), // Porto, Portugal
              initialZoom: 12,
              minZoom: 2,
              maxZoom: 20,
              interactionOptions: const InteractionOptions(
                flags: ~InteractiveFlag.doubleTapZoom & ~InteractiveFlag.rotate,
              ),
              onMapReady: () async {
                setState(() {
                  _lastZoom = 0;
                  _currentZoom = 12;
                });
                _fetch('');
                _fetch('').then((_) => _createPins());
              },
              onPointerUp: (event, point) async {
                if (_canFetchRelease ||
                    (_lastZoom >= _thresholdZoomForPins &&
                        _currentZoom <= _thresholdZoomForPins)) {
                  _canFetchRelease = false;
                  await _fetch(_usernameController.text.trim());
                  _createPins();
                  Future.delayed(Duration(milliseconds: 500), () {
                    _canFetchRelease = true;
                  });
                }
              },
              onPositionChanged: (position, _) async {
                setState(() {
                  _lastZoom = _currentZoom;
                  _currentZoom = position.zoom;
                });
                if (_lastZoom != _currentZoom &&
                    _currentZoom <= _thresholdZoomForPins) {
                  _createClusters();
                } else if (_lastZoom <= _thresholdZoomForPins !=
                    _currentZoom <= _thresholdZoomForPins) {
                  _createMarkers();
                } else if (_lastZoom <= _thresholdZoomForThumbnail !=
                    _currentZoom <= _thresholdZoomForThumbnail) {
                  _createMarkers();
                } else if (_canFetch ||
                    (_lastZoom >= _thresholdZoomForPins &&
                        _currentZoom <= _thresholdZoomForPins)) {
                  _canFetch = false;
                  await _fetch(_usernameController.text.trim());
                  _createPins();
                  Future.delayed(Duration(milliseconds: 500), () {
                    _canFetch = true;
                  });
                }
              },
            ),
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDisplay = Marker(
                      point: LatLng(0, 0),
                      child: Text(''),
                    );
                    _createPins();
                  });
                },
                child: TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: ['a', 'b', 'c'],
                  userAgentPackageName: 'dev.fleaflet.flutter_map.example',
                  tileBuilder: widget.darkMode ? _darkModeTileBuilder : null,
                ),
              ),
              MarkerLayer(markers: _markers, rotate: true),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: MediaQuery.of(context).padding.top + 30.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      focusNode: _focusNode,
                      controller: _usernameController,
                      onSubmitted: (value) async {
                        await _fetch(value.trim());
                        _createPins();
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        filled: true,
                        fillColor:
                            widget.darkMode
                                ? Color.fromRGBO(
                                  32,
                                  30,
                                  80,
                                  isFocused ? 1 : 0.8,
                                )
                                : Color.fromRGBO(
                                  255,
                                  255,
                                  255,
                                  isFocused ? 1 : 0.8,
                                ),
                        hintStyle:
                            widget.darkMode
                                ? GoogleFonts.montserrat(
                                  color: Colors.grey[500],
                                )
                                : null,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon:
                            widget.darkMode
                                ? Icon(Icons.search, color: Colors.grey[500])
                                : Icon(Icons.search),
                        suffixIcon:
                            _usernameController.text.isNotEmpty
                                ? IconButton(
                                  icon:
                                      widget.darkMode
                                          ? Icon(
                                            Icons.clear,
                                            color: Colors.grey[500],
                                          )
                                          : Icon(Icons.clear),
                                  onPressed: () {
                                    _usernameController.clear();
                                    setState(() {});
                                  },
                                )
                                : null,
                      ),
                      style:
                          widget.darkMode
                              ? GoogleFonts.montserrat(color: Colors.white)
                              : null,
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
              plantSpecie.commonName.length * 14 + 30,
              plantSpecie.scientificName.length * 10 + 30,
            ) +
            30,
        height: 70,
        point: plantFindingInfo.location,
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PlantPage(
                      plant: {'scientificName': plantSpecie.scientificName},
                      darkMode: widget.darkMode,
                    ),
              ),
            );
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
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      plantSpecie.scientificName,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: Colors.black,
                      ),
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

  Marker buildClusterMarker(Cluster cluster) {
    final width = _mapController.camera.getWorldWidthAtZoom(
      _mapController.camera.zoom,
    );
    final displayNumbers = cluster.getSize(width) >= 20;
    return Marker(
      width: cluster.getSize(width),
      height: cluster.getSize(width),
      point: cluster.location,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cluster.getColor(),
          shape: BoxShape.rectangle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child:
            displayNumbers
                ? Text(
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  cluster.quantity.toString(),
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                )
                : null,
      ),
    );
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
      debugPrint('No service.');
      return;
    }
    PermissionStatus permissionGranted =
        await _locationController.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _locationController.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        debugPrint('No permission.');
        return;
      }
    }
    _locationController.onLocationChanged.listen((
      LocationData currentLocation,
    ) {
      if (currentLocation.latitude != null &&
          currentLocation.longitude != null) {
        if (mounted) {
          setState(() {
            _currentPosition = LatLng(
              currentLocation.latitude!,
              currentLocation.longitude!,
            );
            _markers.remove(_positionMarker);
            _buildPositionMarker();
            _markers.insert(0, _positionMarker);
          });
          debugPrint(_currentPosition.toString());
        }
      }
    });
  }
}
