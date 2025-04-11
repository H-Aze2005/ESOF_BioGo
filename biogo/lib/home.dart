import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart'; // For generating unique image names
import 'package:google_fonts/google_fonts.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  File? _image;
  String _result = '';
  String _username = '';
  List<Map<String, dynamic>> _userSpecies = [];

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchUsername(); // Fetch the username when the page initializes
    _fetchUsername().then((_) => _fetchUserSpecies());
  }

  Future<void> _fetchUsername() async {
    try {
      // Get the current user's ID from Firebase Authentication
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Debug: Print the UID of the logged-in user
        print('Logged-in user UID: ${user.uid}');

        // Query Firestore for the document where the uid field matches the logged-in user's UID
        final querySnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('uid', isEqualTo: user.uid)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          // Get the first document from the query result
          final userDoc = querySnapshot.docs.first;

          // Debug: Print the fetched document data
          print('User document data: ${userDoc.data()}');

          // Extract the username field
          final username = userDoc.data()['username'];
          if (username != null) {
            setState(() {
              _username = username; // Set the username
            });
          } else {
            print('Username field is missing in the document.');
            setState(() {
              _username = 'No Username'; // Default to 'No Username' if the field is missing
            });
          }
        } else {
          // Debug: No document found for the given UID
          print('No document found for UID: ${user.uid}');
          setState(() {
            _username = 'Guest'; // Default to 'Guest' if no matching document exists
          });
        }
      } else {
        // Debug: No user is logged in
        print('No user is logged in.');
        setState(() {
          _username = 'Guest'; // Default to 'Guest' if no user is logged in
        });
      }
    } catch (e) {
      // Debug: Print the error
      print('Error fetching username: $e');
      setState(() {
        _username = 'Error'; // Display 'Error' if something goes wrong
      });
    }
  }

  Future<void> _fetchUserSpecies() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final findingsSnapshot = await FirebaseFirestore.instance
          .collection('plantFindings')
          .where('userId', isEqualTo: user.uid)
          .get();

      List<Map<String, dynamic>> speciesList = [];

      for (var findingDoc in findingsSnapshot.docs) {
        final findingData = findingDoc.data();
        final speciesId = findingDoc['plantSpeciesId'];
        final speciesDoc = await FirebaseFirestore.instance
            .collection('plantSpecies')
            .doc(speciesId)
            .get();

        if (speciesDoc.exists) {
          final speciesData = speciesDoc.data()!;

          // Merge species data with image URL and other fields from finding
          final mergedData = {
            ...speciesData,
            'imageUrl': findingData['imageUrl'], // 🔥 from finding
            'findingId': findingDoc.id,
            'timestamp': findingData['timestamp'],
          };

          speciesList.add(mergedData);
        }
      }

      setState(() {
        _userSpecies = speciesList;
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
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("No user logged in.");
        return;
      }

      final plantSpeciesRef = FirebaseFirestore.instance.collection('plantSpecies');
      final plantFindingsRef = FirebaseFirestore.instance.collection('plantFindings');

      // Check if plant already exists in the database
      QuerySnapshot plantQuery = await plantSpeciesRef.where('scientificName', isEqualTo: plantName).get();

      String plantSpeciesId;
      if (plantQuery.docs.isNotEmpty) {
        // If the plant exists, get its ID
        plantSpeciesId = plantQuery.docs.first.id;
      } else {
        // If not, create a new plant species entry
        DocumentReference newPlant = await plantSpeciesRef.add({
          'scientificName': plantName,
          'commonName': "Unknown", // You can enhance this with an API
          'description': "No description available."
        });
        plantSpeciesId = newPlant.id;
      }

      // Upload image to Firebase Storage
      final uuid = Uuid().v4(); // Unique name for image
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('plant_images/${user.uid}/$uuid.jpg');

      await storageRef.putFile(_image!);
      final imageUrl = await storageRef.getDownloadURL();

      // Save the user's plant finding
      await plantFindingsRef.add({
        'userId': user.uid,
        'plantSpeciesId': plantSpeciesId,
        'imageUrl': imageUrl,
        'findingLocation': 'Unknown',
        'timestamp': FieldValue.serverTimestamp(),
      });

      _fetchUserSpecies();
      print("Plant finding saved successfully!");
    } catch (e) {
      print("Error saving plant finding: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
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

                        return Container(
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