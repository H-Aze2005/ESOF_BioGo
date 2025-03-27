import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  File? _image;
  String _result = '';
  String _username = '';

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchUsername(); // Fetch the username when the page initializes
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

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });

      String result = await _apiService.identifyPlant(_image!);
      setState(() {
        _result = result;
      });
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
                    : Image.file(_image!),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _pickImage,
                  child: Text('Pick Image'),
                ),
                SizedBox(height: 20),
                Text(_result),
              ],
            ),
          ),
        ],
      ),
    );
  }
}