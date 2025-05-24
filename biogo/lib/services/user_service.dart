import 'dart:io';
import 'package:biogo/services/points_calculations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';
import 'package:biogo/services/gemini_service.dart';

class UserService {
  static Future<bool> isLoggedIn() async {
    var user = FirebaseAuth.instance.currentUser;
    return user != null;
  }

  static Future<String> fetchUsername() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where('uid', isEqualTo: user.uid)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first;
        return userDoc.data()['username'] ?? 'No Username';
      } else {
        return 'Guest';
      }
    } else {
      return 'Guest';
    }
  }

  static Future<String?> fetchAvatarUrl() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");

    final querySnapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .where('uid', isEqualTo: user.uid)
            .get();

    if (querySnapshot.docs.isEmpty) return null;

    final doc = querySnapshot.docs.first;
    final avatarId = doc.data()['avatarId'];

    if (avatarId == null) return null;

    final query =
        await FirebaseFirestore.instance
            .collection('avatars')
            .where('id', isEqualTo: avatarId)
            .limit(1)
            .get();

    if (query.docs.isEmpty) {
      print("No avatar found for id: $avatarId");
      return null;
    }

    final url = query.docs.first.data()['url'];

    return url;
  }

  static Future<bool> fetchDarkMode() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where('uid', isEqualTo: user.uid)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first;
        return userDoc.data()['darkMode'] ?? false;
      }
    }
    return false;
  }

  static Future<void> updateDarkMode(bool mode) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where('uid', isEqualTo: user.uid)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first;
        await userDoc.reference.update({'darkMode': mode});
      }
    }
  }

  static Future<List<Map<String, dynamic>>> fetchUserSpecies() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final findingsSnapshot =
        await FirebaseFirestore.instance
            .collection('plantFindings')
            .where('userId', isEqualTo: user.uid)
            .get();

    // Get only the latest finding per species
    Map<String, QueryDocumentSnapshot> latestFindings = {};

    for (var doc in findingsSnapshot.docs) {
      final data = doc.data();
      final speciesId = data['plantSpeciesId'];
      final timestamp = data['timestamp'];

      if (!latestFindings.containsKey(speciesId)) {
        latestFindings[speciesId] = doc;
      } else {
        final existingData =
            latestFindings[speciesId]!.data() as Map<String, dynamic>;
        final existingTimestamp = existingData['timestamp'];
        if (timestamp != null &&
            existingTimestamp != null &&
            timestamp.compareTo(existingTimestamp) > 0) {
          latestFindings[speciesId] = doc;
        }
      }
    }

    // Merge the findings into a single List
    List<Map<String, dynamic>> speciesList = [];

    for (var findingDoc in latestFindings.values) {
      final findingData = findingDoc.data() as Map<String, dynamic>;
      final speciesId = findingData['plantSpeciesId'];

      final speciesDoc =
          await FirebaseFirestore.instance
              .collection('plantSpecies')
              .doc(speciesId)
              .get();

      if (speciesDoc.exists) {
        final speciesData = speciesDoc.data()!;
        final mergedData = {
          ...speciesData,
          'imageUrl': findingData['imageUrl'],
          'findingId': findingDoc.id,
          'timestamp': findingData['timestamp'],
          'location': findingData['location'],
          'images': findingData['images'],
        };
        speciesList.add(mergedData);
      }
    }

    return speciesList;
  }

  static Future<Map<String, dynamic>> fetchUserFindings(
    String scientificName,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    final speciesQuery =
        await FirebaseFirestore.instance
            .collection('plantSpecies')
            .where('scientificName', isEqualTo: scientificName)
            .limit(1)
            .get();

    if (speciesQuery.docs.isEmpty) {
      return {};
    }

    final speciesDoc = speciesQuery.docs.first;
    final speciesId = speciesDoc.id;
    final speciesData = speciesDoc.data();

    final findingsQuery =
        await FirebaseFirestore.instance
            .collection('plantFindings')
            .where('userId', isEqualTo: user.uid)
            .where('plantSpeciesId', isEqualTo: speciesId)
            .get();

    final locations =
        findingsQuery.docs
            .map((doc) => doc.data()['location'])
            .where((loc) => loc != null)
            .toList();

    final images =
        findingsQuery.docs
            .map((doc) => doc.data()['images'] ?? [])
            .expand((imageList) => imageList)
            .toList();

    return {...speciesData, 'locations': locations, 'images': images};
  }

  Future<void> addSpeciesToCollection(
    List<File> images,
    String plantName,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No user logged in.");

    final plantSpeciesRef = FirebaseFirestore.instance.collection(
      'plantSpecies',
    );
    final plantFindingsRef = FirebaseFirestore.instance.collection(
      'plantFindings',
    );
    final plantUserFindingsRef = FirebaseFirestore.instance.collection(
      'plantUserFindings',
    );
    final usersRef = FirebaseFirestore.instance.collection('users');

    QuerySnapshot plantQuery =
        await plantSpeciesRef
            .where('scientificName', isEqualTo: plantName)
            .get();

    String plantSpeciesId;
    if (plantQuery.docs.isNotEmpty) {
      plantSpeciesId = plantQuery.docs.first.id;
    } else {
      DocumentReference newPlant = await plantSpeciesRef.add({
        'scientificName': plantName,
        'commonName': await GeminiService().generateResponse(
          'return only the comon name (1) of the $plantName',
        ),
        'description': await GeminiService().generateResponse(
          'return to me a description of the $plantName',
        ),
      });
      plantSpeciesId = newPlant.id;
    }

    // Add images to Firebase Storage
    List<String> allImageUrl = [];

    for (File image in images) {
      final uuid = Uuid().v4();
      final storageRef = FirebaseStorage.instance.ref().child(
        'plant_images/${user.uid}/$uuid.jpg',
      );

      await storageRef.putFile(image);
      final imageUrl = await storageRef.getDownloadURL();
      allImageUrl.add(imageUrl);
    }

    // Get user location
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    await plantFindingsRef.add({
      'userId': user.uid,
      'plantSpeciesId': plantSpeciesId,
      'imageUrl': allImageUrl[0],
      'images': allImageUrl,
      'location': GeoPoint(position.latitude, position.longitude),
      'timestamp': FieldValue.serverTimestamp(),
      'lat': position.latitude,
      'lng': position.longitude,
    });
    //cluster manage
    final double clusterLatitude = (position.latitude / 0.5).round() * 0.5;
    final double clusterLongitude = (position.longitude / 0.5).round() * 0.5;
    //cluster query
    final queryCluster =
        await FirebaseFirestore.instance
            .collection('plantFindingClusters')
            .where('userId', isEqualTo: user.uid)
            .where('lat', isEqualTo: clusterLatitude)
            .where('lng', isEqualTo: clusterLongitude)
            .get();
    //se existe
    if (queryCluster.docs.isNotEmpty) {
      final docRef = queryCluster.docs.first.reference;
      await docRef.update({'amount': FieldValue.increment(1)});
    } else {
      await FirebaseFirestore.instance.collection('plantFindingClusters').add({
        'lat': clusterLatitude,
        'lng': clusterLongitude,
        'amount': 1,
        'userId': user.uid,
      });
    }

    // Update or create entry in plantUserFindings
    final userFindingsDoc = await plantUserFindingsRef.doc(user.uid).get();

    bool alreadyIdentified = false;
    int timesIdentified = 0;

    if (userFindingsDoc.exists) {
      // Update existing entry
      Map<String, dynamic> speciesMap =
          userFindingsDoc.data()?['species'] ?? {};
      if (speciesMap.containsKey(plantSpeciesId)) {
        alreadyIdentified = true;
        timesIdentified = speciesMap[plantSpeciesId];
        speciesMap[plantSpeciesId] += 1;
      } else {
        speciesMap[plantSpeciesId] = 1;
      }
      await plantUserFindingsRef.doc(user.uid).update({'species': speciesMap});
    } else {
      // Create new entry
      await plantUserFindingsRef.doc(user.uid).set({
        'userID': user.uid,
        'species': {plantSpeciesId: 1},
      });
    }
    // Calculate points using PointsCalculations
    final pointsCalculator = PointsCalculations();
    final pointsEarned = pointsCalculator.calculatePoints(
      alreadyIdentified: alreadyIdentified,
      timesIdentified: timesIdentified,
    );

    // Update user's points in the users collection
    final userDoc = await usersRef.doc(user.uid).get();
    if (userDoc.exists) {
      final currentPoints = userDoc.data()?['points'] ?? 0;
      final currentWeeklyPoints = userDoc.data()?['weeklyPoints'] ?? 0;
      await usersRef.doc(user.uid).update({
        'points': currentPoints + pointsEarned,
        'weeklyPoints': currentWeeklyPoints + pointsEarned,
      });
    }
  }

  Future<int> calculatePointsForSpecies(String scientificName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No user logged in.");

    final plantSpeciesRef = FirebaseFirestore.instance.collection(
      'plantSpecies',
    );
    final plantUserFindingsRef = FirebaseFirestore.instance.collection(
      'plantUserFindings',
    );

    // Convert the scientific name into the corresponding plantSpeciesId
    final plantQuery =
        await plantSpeciesRef
            .where('scientificName', isEqualTo: scientificName)
            .get();

    if (plantQuery.docs.isEmpty) {
      // throw Exception("Plant species with scientific name '$scientificName' not found.");
      return 10;
    }

    final plantSpeciesId = plantQuery.docs.first.id;

    // Fetch the user's plantUserFindings document
    final userFindingsDoc = await plantUserFindingsRef.doc(user.uid).get();

    bool alreadyIdentified = false;
    int timesIdentified = 0;

    if (userFindingsDoc.exists) {
      Map<String, dynamic> speciesMap =
          userFindingsDoc.data()?['species'] ?? {};
      if (speciesMap.containsKey(plantSpeciesId)) {
        alreadyIdentified = true;
        timesIdentified = speciesMap[plantSpeciesId];
      }
    }

    final pointsCalculator = PointsCalculations();
    return pointsCalculator.calculatePoints(
      alreadyIdentified: alreadyIdentified,
      timesIdentified: timesIdentified,
    );
  }

  static Future<int> fetchUserPoints() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No user logged in.");

    final userDoc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

    if (userDoc.exists) {
      return userDoc.data()?['points'] ?? 0;
    } else {
      return 0;
    }
  }

  static Future<int> fetchUserSpeciesCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("No user logged in.");

    final plantUserFindingsDoc =
        await FirebaseFirestore.instance
            .collection('plantUserFindings')
            .doc(user.uid)
            .get();

    if (plantUserFindingsDoc.exists) {
      final speciesMap = plantUserFindingsDoc.data()?['species'] ?? {};
      return speciesMap.length;
    } else {
      return 0;
    }
  }
}
