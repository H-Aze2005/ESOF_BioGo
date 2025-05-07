import 'package:biogo/services/user_service.dart';
import 'package:biogo/widgets/photoGallery.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

class PlantPage extends StatefulWidget {
  final Map<String, dynamic> plant;
  final void Function(Map<String, dynamic>) setSelectPlant;

  const PlantPage({super.key, required this.plant, required this.setSelectPlant});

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
            decoration: const BoxDecoration(color: Colors.white),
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
                PhotoGalleryView(
                  photoUrls: plant['images'],
                ),
                Expanded(child: PlantDetailSection(plant: plant)),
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
                // onPressed: () {
                //   setState(() {
                //     showPhoto = !showPhoto;
                //   });
                // },
                onPressed: () {widget.setSelectPlant({});},
                // onPressed: () {print(widget.plant);},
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

  const PlantDetailSection({super.key, required this.plant});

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
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                    'Encontrada 1 vez',
                    Icons.location_on,
                    city ?? 'Loading...',
                  ),
                ),
              ),

            ],
          ),
          const SizedBox(height: 24),

          // // Horizontal Menu
          // SizedBox(
          //   height: 40,
          //   child: ListView.builder(
          //     scrollDirection: Axis.horizontal,
          //     itemCount: tabs.length,
          //     itemBuilder: (context, index) {
          //       final isSelected = index == selectedTabIndex;
          //       return GestureDetector(
          //         onTap: () => setState(() => selectedTabIndex = index),
          //         child: Container(
          //           margin: const EdgeInsets.only(right: 16),
          //           padding: const EdgeInsets.symmetric(horizontal: 12),
          //           decoration: BoxDecoration(
          //             border: Border(
          //               bottom: BorderSide(
          //                 color: isSelected ? Colors.indigo : Colors.transparent,
          //                 width: 2,
          //               ),
          //             ),
          //           ),
          //           child: Center(
          //             child: Text(
          //               tabs[index],
          //               style: TextStyle(
          //                 fontSize: 16,
          //                 fontWeight: FontWeight.w500,
          //                 color: isSelected ? Colors.indigo : Colors.grey,
          //               ),
          //             ),
          //           ),
          //         ),
          //       );
          //     },
          //   ),
          // ),
          // const SizedBox(height: 16),

          // // Tab content (scrollable with tab menu)
          // Expanded(
          //   child: SingleChildScrollView(
          //     child: selectedTabIndex == 0
          //         ? Text(
          //       // plant['description'],
          //       'O copypasta do Navy Seal é um famoso copypasta, principalmente na anglofonia. Um longo e comicamente escrito parágrafo de um ataque agressivo contra um "garoto", escrito na voz do "cara durão" estereotipado, listando realizações absurdas, como ter "mais de 300 mortes confirmadas" e ser "treinado em táticas de gorila". Esta copypasta é frequentemente repostada como uma reação exagerada humorística a um insulto e acredita-se que tenha originado uma postagem em uma board de mensagens do 4chan em 11 de novembro de 2010.[5] Existe uma versão abrasileirada deste copypasta, listando as mesma realizações, mas no Exército Brasileiro e outras organizações brasileiras.[6]',
          //       style: const TextStyle(fontSize: 16, color: Colors.black87),
          //     )
          //         : Text(
          //       'Conteúdo da aba: ${tabs[selectedTabIndex]}\n\n'
          //           'Lorem ipsum dolor sit amet, consectetur adipiscing elit...',
          //       style: const TextStyle(fontSize: 16, color: Colors.black87),
          //     ),
          //   ),
          // ),
          // Tab content (scrollable)
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                plant['description'],
                style: const TextStyle(fontSize: 16, color: Colors.black87),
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
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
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
              Icon(icon, size: 16, color: Colors.indigo),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}