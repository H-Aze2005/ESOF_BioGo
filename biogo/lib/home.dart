import 'package:flutter/material.dart';
import 'services/user_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'widgets/plant_page.dart';

class Home extends StatefulWidget {
  final bool isVisible;
  final bool darkMode;

  const Home({super.key, required this.isVisible, required this.darkMode});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> _userSpecies = [];
  String _searchQuery = '';
  String _sortOption = 'Latest';
  List<Map<String, dynamic>> _filteredSpecies = [];
  bool _wasVisible = false;
  String _loadingPoints = '...';
  String _loadingSpecies = '...';

  @override
  void initState() {
    super.initState();
    _fetchUserSpecies();
  }

  @override
  void didUpdateWidget(covariant Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !_wasVisible) {
      _fetchUserSpecies();
    }
    _wasVisible = widget.isVisible;
  }

  Future<void> _fetchUserSpecies() async {
    try {
      List<Map<String, dynamic>> species = await UserService.fetchUserSpecies();
      setState(() {
        _userSpecies = species;
      });
      _applyFilters();
    } catch (e) {
      debugPrint('Error fetching user species: $e');
    }
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = _userSpecies.where((plant) {
      final commonName = (plant['commonName'] ?? '').toLowerCase();
      final scientificName = (plant['scientificName'] ?? '').toLowerCase();
      return commonName.contains(_searchQuery.toLowerCase()) ||
          scientificName.contains(_searchQuery.toLowerCase());
    }).toList();

    switch (_sortOption) {
      case 'A-Z':
        filtered.sort((a, b) => (a['commonName'] ?? '').compareTo(b['commonName'] ?? ''));
        break;
      case 'Z-A':
        filtered.sort((a, b) => (b['commonName'] ?? '').compareTo(a['commonName'] ?? ''));
        break;
      case 'Oldest':
        filtered.sort((a, b) => (a['timestamp'] ?? Timestamp.now()).compareTo(b['timestamp'] ?? Timestamp.now()));
        break;
      case 'Latest':
      default:
        filtered.sort((a, b) => (b['timestamp'] ?? Timestamp.now()).compareTo(a['timestamp'] ?? Timestamp.now()));
        break;
    }

    setState(() {
      _filteredSpecies = filtered;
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
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset(
              'public/blob.png',
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height:50),
                  // Row for user points and species count
                  Padding(
                    padding: EdgeInsets.only(left: 30.0, right: 30.0, bottom: 8, top: MediaQuery.of(context).padding.top + 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // User points
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Points: ',
                              style: GoogleFonts.montserrat(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                              ),
                            ),
                            FutureBuilder<int>(
                              future: UserService.fetchUserPoints(), // Fetch points as a Future<int>
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                                    ).createShader(bounds),
                                    child: Text(
                                      _loadingPoints, // Convert the int to String
                                      style: GoogleFonts.montserrat(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white, // required for ShaderMask
                                      ),
                                    ),
                                  );
                                } else if (snapshot.hasError) {
                                  return Text(
                                    'Error', // Show error text if something goes wrong
                                    style: GoogleFonts.montserrat(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  );
                                } else {
                                  _loadingPoints = '${snapshot.data}';
                                  return ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                                    ).createShader(bounds),
                                    child: Text(
                                      '${snapshot.data}', // Convert the int to String
                                      style: GoogleFonts.montserrat(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white, // required for ShaderMask
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        // Number of plant species found
                        Row(
                          children: [
                            Icon(Icons.eco, color: Colors.green, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Species: ',
                              style: GoogleFonts.montserrat(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                              ),
                            ),
                            FutureBuilder<int>(
                              future: UserService.fetchUserSpeciesCount(), // Fetch species count as a Future<int>
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                                    ).createShader(bounds),
                                    child: Text(
                                      _loadingSpecies,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white, // required for ShaderMask
                                      ),
                                    ),
                                  );
                                } else if (snapshot.hasError) {
                                  return Text(
                                    'Error', // Show error text if something goes wrong
                                    style: GoogleFonts.montserrat(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  );
                                } else {
                                  _loadingSpecies = '${snapshot.data}';
                                  return ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                                    ).createShader(bounds),
                                    child: Text(
                                      '${snapshot.data}', // Convert the int to String
                                      style: GoogleFonts.montserrat(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white, // required for ShaderMask
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                  child: Row(
                    children: [
                      // Search Bar
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(50, 48, 123, 221),
                                spreadRadius: 1,
                                blurRadius: 20,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            style: GoogleFonts.montserrat(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: widget.darkMode ? GoogleFonts.montserrat(color: Colors.grey[500]) : null,
                              prefixIcon: Icon(Icons.search, size: 22, color: widget.darkMode ? Colors.grey[500] : const Color.fromARGB(255, 131, 131, 131)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                            onChanged: (value) {
                              _searchQuery = value;
                              _applyFilters();
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      // Filter Button with Icon
                      Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(50, 48, 123, 221),
                              spreadRadius: 1,
                              blurRadius: 20,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            cardColor: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                          ),
                          child: PopupMenuButton<String>(
                            color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                            tooltip: 'Sort',
                            icon: Icon(Icons.tune, size: 22, color: const Color.fromARGB(255, 131, 131, 131)),
                            onSelected: (value) {
                              setState(() {
                                _sortOption = value;
                              });
                              _applyFilters();
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            itemBuilder: (context) => [
                              'Latest',
                              'Oldest',
                              'A-Z',
                              'Z-A',
                            ].map((option) {
                              return PopupMenuItem<String>(
                                value: option,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minWidth: 50, maxWidth: 100),
                                  child: Text(
                                    option,
                                    style: GoogleFonts.montserrat(fontSize: 14, color: widget.darkMode ? Colors.white : Colors.black),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12.0, bottom: 85.0, left: 12.0, right: 12.0),
                    child: GridView.builder(
                      itemCount: _filteredSpecies.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 3 / 4,
                      ),
                      itemBuilder: (context, index) {
                        final plant = _filteredSpecies[index];
                        final imageUrl = plant['imageUrl'];

                        // Plant card
                        return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PlantPage(plant: plant, darkMode: widget.darkMode),
                                ),
                              );
                            },
                          child: Container(
                            decoration: BoxDecoration(
                              color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromRGBO(48, 123, 221, 0.2),
                                  blurRadius: 6,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: AspectRatio(
                                    aspectRatio: 1, // ensures the image is square
                                    child: imageUrl != null
                                        ? Image.network(
                                            imageUrl,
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

                                // Plant info
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0, left: 12.0, right: 12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min, // Ensures the column takes only the necessary space
                                    children: [
                                      Text(
                                        plant['commonName'] ?? 'Unknown',
                                        style: GoogleFonts.montserrat(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                                        ),
                                        maxLines: 1, // Limits the text to one line
                                        overflow: TextOverflow.ellipsis, // Adds ellipsis if the text overflows
                                      ),
                                      Text(
                                        plant['scientificName'] ?? '',
                                        style: GoogleFonts.montserrat(
                                          fontStyle: FontStyle.italic,
                                          fontSize: 11,
                                          color: widget.darkMode ? Colors.grey[400] : Colors.grey[700],
                                        ),
                                        maxLines: 1, // Limits the text to one line
                                        overflow: TextOverflow.ellipsis, // Adds ellipsis if the text overflows
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}