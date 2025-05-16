import 'package:biogo/services/user_service.dart';
import 'package:biogo/widgets/photoGallery.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

class PlantPage extends StatefulWidget {
  final Map<String, dynamic> plant;
  final bool darkMode;

  const PlantPage({super.key, required this.plant, required this.darkMode});

  @override
  _PlantPageState createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  Map<String, dynamic> plant = {
    'scientificName': 'Loading',
    'commonName': 'Loading',
    'images': [],
    'description': 'Loading',
  };

  void _loadPlant() async {
    Map<String, dynamic>? _plant = await UserService.fetchUserFindings(widget.plant['scientificName']);
    setState(() {
      plant = _plant;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadPlant();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset('public/blob.png'),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                PhotoGalleryView(
                  photoUrls: plant['images'],
                ),
                Expanded(child: PlantDetailSection(plant: plant, darkMode: widget.darkMode)),
              ],
            ),
          ),
          // Back Button
          Positioned(
            top: 20,
            left: 15,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black, size: 28),
                onPressed: () {Navigator.of(context).pop();},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<String?> getCityFromLatLng(double latitude, double longitude) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
    if (placemarks.isNotEmpty) {
      final placemark = placemarks.first;
      return placemark.locality ??
          placemark.subAdministrativeArea ??
          placemark.administrativeArea ??
          placemark.country;
    }
  } catch (e) {
    print('Geocoding error: $e');
  }
  return null;
}


class PlantDetailSection extends StatefulWidget {
  final Map<String, dynamic> plant;
  final bool darkMode;

  const PlantDetailSection({super.key, required this.plant, required this.darkMode});

  @override
  State<PlantDetailSection> createState() => _PlantDetailSectionState();
}

class _PlantDetailSectionState extends State<PlantDetailSection> {
  String? city;
  int selectedTabIndex = 0;

  void _loadCityName() async {
    if (widget.plant['locations'] == null || widget.plant['locations'] is! List) {
      print("No valid locations found.");
      return;
    }

    final Set<String> uniqueCityNames = {};

    for (var point in widget.plant['locations']) {
      final cityName = await getCityFromLatLng(
        point.latitude,
        point.longitude,
      );
      if (cityName != null && cityName != '') uniqueCityNames.add(cityName);
    }

    final cityNames = uniqueCityNames.join(', ');

    setState(() {
      city = cityNames;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadCityName();
  }

  @override
  void didUpdateWidget(covariant PlantDetailSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.plant != oldWidget.plant) {
      _loadCityName(); // Reload city when plant updates
    }
  }


  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final findingsAmount = plant['locations']?.length ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 30.0),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            plant['commonName'].toString().replaceAll(RegExp('\\\n'), ''),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)),
          ),
          const SizedBox(height: 16),

          // Fields side by side
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildField('Nome Científico', plant['scientificName']),
              const SizedBox(width: 30), // this serves as a minimum distance between the two
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _buildFieldWithIcon(
                    'Encontrada $findingsAmount vez${findingsAmount == 1 ? '' : 'es'}',
                    Icons.location_on,
                    city ?? 'Loading...',
                  ),
                ),
              ),

            ],
          ),
          const SizedBox(height: 24),

          // Tab content (scrollable)
          Expanded(
            child: SingleChildScrollView(
              child: MarkdownBody(
                data: plant['description'],
                styleSheet: MarkdownStyleSheet(
                  p: TextStyle(
                    fontSize: 16,
                    color: widget.darkMode ? const Color.fromRGBO(225, 225, 225, 1) : Colors.black87,
                  ),
                  strong: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                  ),
                  em: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: widget.darkMode ? Colors.white70 : Colors.black54,
                  ),
                  // Add more styles as needed
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0))),
      ],
    );
  }

  Widget _buildFieldWithIcon(String label, IconData icon, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Icon(icon, size: 16, color: widget.darkMode ? Colors.white70 : Colors.indigo),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(fontWeight: FontWeight.bold, color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}