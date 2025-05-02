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
  // bool showPhoto = true;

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
                // if (showPhoto)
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
                Expanded(child: PlantDetailSection(plant: widget.plant)),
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

  const PlantDetailSection({super.key, required this.plant});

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
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                // '${((widget.plant['location'].latitude * 1000).round()/1000).toString()}, ${((widget.plant['location'].longitude * 1000).round()/1000).toString()}',
                // getCityFromLatLng(widget.plant['location'].latitude, widget.plant['location'].longitude).toString()
                city ?? 'Loading...'
              )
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
                // plant['description'],
                "## Tulipa gesneriana: The Classic Tulip *Tulipa gesneriana*, also known as the **common tulip** or **garden tulip**, is one of the most widely cultivated and recognized tulip species. It's the quintessential tulip, often conjured in images and used to represent spring, beauty, and the Netherlands. Here's a more detailed description: **Appearance:** * **Flowers:** * Typically cup-shaped, though the exact form can vary significantly based on cultivar. * Come in a vast array of colors, including red, yellow, pink, purple, orange, white, and various combinations. * Petals are typically smooth and rounded, but can also be fringed, ruffled, or striped depending on the cultivar. * Flowers are solitary, borne on a single stem. * Bloom time varies depending on the variety and growing conditions, but generally flowers in spring. * **Leaves:** * Broad, lance-shaped, and usually a blue-green color. * Arise from the base of the plant, encircling the stem. * Their size and color can also vary depending on the cultivar. * **Stem:** * Erect and sturdy, supporting the flower. * The height of the stem varies greatly depending on the cultivar, ranging from short and compact to tall and stately. * **Bulb:** * The plant grows from a bulb, which stores energy for the next growing season. * The bulb is typically round or ovoid in shape. **Cultivation and Characteristics:** * **Origin:** While the wild progenitor of the common tulip likely originated in the mountainous regions of Central Asia (like the Pamir and Hindu Kush mountains), *Tulipa gesneriana* as we know it today is a product of extensive breeding and hybridization. * **Growing Conditions:** * Prefers full sun to partial shade. * Requires well-drained soil to prevent bulb rot. * Generally cold-hardy and can withstand winter temperatures, especially in regions with snow cover. * **Uses:** * Primarily grown as an ornamental plant in gardens, parks, and public spaces. * Popular for cut flowers. * Has played a significant role in the floral industry and history. * **Varieties/Cultivars:** * There are thousands of cultivars, categorized by factors such as flower shape, bloom time, and color. Examples include: * Single Early * Double Early * Triumph * Darwin Hybrid * Lily-flowered * Fringed * Parrot * Double Late * **Significance:** The common tulip is not only a beautiful flower but also a symbol of spring, rebirth, and the Dutch Golden Age. It has a rich history, playing a part in trade, culture, and even economic bubbles. In summary, *Tulipa gesneriana* is a diverse and beautiful species of tulip, cultivated for its vibrant colors, elegant form, and historical significance. It remains a beloved flower worldwide. ",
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
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.indigo),
            const SizedBox(width: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}