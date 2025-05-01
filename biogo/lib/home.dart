import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'services/api_service.dart';
import 'services/user_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/plantPage.dart';


class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  File? _image;
  String _result = '';
  String _username = '';
  Map<String, dynamic> selectPlant = {};
  List<Map<String, dynamic>> _userSpecies = [];

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // TODO: can delete the first fetchUsername() ?
    _fetchUsername(); // Fetch the username when the page initializes
    _fetchUsername().then((_) => _fetchUserSpecies());
  }

  Future<void> _fetchUsername() async {
    try {
      String name = await UserService.fetchUsername();
      setState(() {
        _username = name;
      });
    } catch (e) {
      print('Error fetching username: $e');
      setState(() {
        _username = 'Error';
      });
    }
  }

  Future<void> _fetchUserSpecies() async {
    try {
      List<Map<String, dynamic>> species = await UserService.fetchUserSpecies();
      setState(() {
        _userSpecies = species;
      });
    } catch (e) {
      print('Error fetching user species: $e');
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });

      // Identify the plant
      String result = await _apiService.identifyPlant(_image!);

      // Save the result to Firestore
      await _savePlantFinding(result);

      setState(() {
        _result = result;
      });
    }
  }

  Future<void> _savePlantFinding(String plantName) async {
    try {
      if (_image == null) return;
      await UserService.savePlantFinding(_image!, plantName);
      await _fetchUserSpecies();
      print("Plant finding saved successfully!");
    } catch (e) {
      print("Error saving plant finding: $e");
    }
  }

  Future<void> _setSelectPlant(Map<String, dynamic> plant) async {
    setState(() {
      selectPlant = plant;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (selectPlant['commonName'] != null) { // if display plant page
      return PlantPage(plant: selectPlant, setSelectPlant: _setSelectPlant);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_username),
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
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
                _image == null
                  ? Text('No image selected.')
                  : SizedBox(
                      height: 150,
                      child: Image.file(_image!, fit: BoxFit.cover),
                    ),
                ElevatedButton(
                  onPressed: _pickImage,
                  child: Text('Pick Image'),
                ),
                Text(_result),
                SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12.0, bottom: 85.0, left: 12.0, right: 12.0),
                    child: GridView.builder(
                      itemCount: _userSpecies.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 3 / 4,
                      ),
                      itemBuilder: (context, index) {
                        final plant = _userSpecies[index];
                        final imageUrl = plant['imageUrl'];

                        // Plant card
                        return GestureDetector(
                          onTap: () => {_setSelectPlant(plant)},
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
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
                                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plant['commonName'] ?? 'Unknown',
                                        style: GoogleFonts.montserrat(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      Text(
                                        plant['scientificName'] ?? '',
                                        style: GoogleFonts.montserrat(
                                          fontStyle: FontStyle.italic,
                                          fontSize: 11,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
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