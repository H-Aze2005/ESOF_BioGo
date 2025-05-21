import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

Future<void> checkAndResetWeeklyPoints() async {
  try {
    // Reference the specific document in the 'global' collection
    final globalDoc = FirebaseFirestore.instance
        .collection('global')
        .doc('variables'); // Use the document ID from your Firestore structure
    final globalData = await globalDoc.get();

    if (globalData.exists) {
      final Timestamp weeklyResetTimestamp = globalData['weeklyReset'];
      final DateTime lastReset = weeklyResetTimestamp.toDate();
      final DateTime now = DateTime.now();

      // Check if a week has passed
      if (now.isAfter(lastReset.add(Duration(days: 7)))) {
        // Calculate the next Monday at 00:00:00
        final DateTime nextMonday = lastReset.add(Duration(days: 7));

        // Update the global weeklyReset field
        await globalDoc.update({'weeklyReset': Timestamp.fromDate(nextMonday)});

        // Reset all users' weeklyPoints to 0
        final usersCollection = FirebaseFirestore.instance.collection('users');
        final batch = FirebaseFirestore.instance.batch();

        final usersSnapshot = await usersCollection.get();
        for (var userDoc in usersSnapshot.docs) {
          batch.update(userDoc.reference, {'weeklyPoints': 0});
        }

        await batch.commit();
        debugPrint('Weekly points reset successfully.');
      }
    } else {
      debugPrint('weeklyReset document does not exist.');
    }
  } catch (e) {
    debugPrint('Error resetting weekly points: $e');
  }
}