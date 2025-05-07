import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

class PlantPage extends StatefulWidget {
  final Map<String, dynamic> plant;
  final void Function(Map<String, dynamic>) setSelectPlant;
  final bool darkMode;

  const PlantPage({super.key, required this.plant, required this.setSelectPlant, required this.darkMode});

  @override
  _PlantPageState createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {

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
            padding: EdgeInsets.only(bottom: 85),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                ClipRRect(
                  child: AspectRatio(
                    aspectRatio: 1.2,
                    child: widget.plant['images'] != null
                        ? Image.network(
                      widget.plant['images'][0],
                      fit: BoxFit.cover,
                    )
                        : Container(
                      color: Colors.green.shade200,
                      child: Center(
                        child: Icon(
                          Icons.image,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: PlantDetailSection(plant: widget.plant, darkMode: widget.darkMode)),
              ],
            ),
          ),
          // Back Button
          Positioned(
            top: 20,
            left: 45,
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
                onPressed: () {widget.setSelectPlant({});},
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
      print("LOCATION:");
      print(placemark.locality ??
          placemark.subAdministrativeArea ??
          placemark.administrativeArea ??
          placemark.country);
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
  final List<String> tabs = ['Biólogo', 'Calendário Sazonal', 'Poema'];
  int selectedTabIndex = 0;

  void _loadCityName() async {
    String? _city = await getCityFromLatLng(
      widget.plant['location'].latitude,
      widget.plant['location'].longitude,
    );
    setState(() {
      city = _city;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadCityName();
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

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
            plant['commonName'],
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0)),
          ),
          const SizedBox(height: 16),

          // Fields side by side
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildField('Nome Científico', plant['scientificName']),
              // TODO: this is hardcoded for now
              _buildFieldWithIcon(
                'Encontrada 1 vez',
                Icons.location_on,
                city ?? 'Loading...'
              )
            ],
          ),
          const SizedBox(height: 24),

          // Tab content (scrollable)
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                plant['description'],
                style: TextStyle(fontSize: 16, color: widget.darkMode ? Color.fromRGBO(225, 225, 225, 1) : Colors.black87),
              )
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
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.indigo),
            const SizedBox(width: 4),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0))),
          ],
        ),
      ],
    );
  }
}