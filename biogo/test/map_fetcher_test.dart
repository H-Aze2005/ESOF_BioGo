import 'package:biogo/map.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('fetchClusters loads valid clusters', () async {
    final fakeFirestore = FakeFirebaseFirestore();

    // Add test cluster document
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 20,
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetchClusters('user123', bounds);

    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.quantity, 20);
    expect(mapFetcher.getClusters().first.location.latitude, 12.0);
    expect(mapFetcher.getClusters().first.location.longitude, 34.0);
  });

  test('fetchClusters works ignores clusters outside', () async {
    final fakeFirestore = FakeFirebaseFirestore();

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 20,
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 90.0,
      'lng': 90.0,
      'amount': 20,
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetchClusters('user123', bounds);

    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.quantity, 20);
    expect(mapFetcher.getClusters().first.location.latitude, 12.0);
    expect(mapFetcher.getClusters().first.location.longitude, 34.0);
  });

  test('fetchClusters works on another use if given an name', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 20,
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 15,
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);

    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.quantity, 20);
    expect(mapFetcher.getClusters().first.location.latitude, 12.0);
    expect(mapFetcher.getClusters().first.location.longitude, 34.0);
  });

  test('fetchClusters works on another use if given an name', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 20,
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 15,
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);
    mapFetcher.setUsername('321');

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);

    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.quantity, 15);
    expect(mapFetcher.getClusters().first.location.latitude, 12.5);
    expect(mapFetcher.getClusters().first.location.longitude, 34.5);
  });

  test('fetch will fetch findings on lower zoom', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 1,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'location': GeoPoint(12, 34),
      'imageUrl': '123',
      'plantSpeciesId': 'specie1',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie1').set({
      'commonName': 'batata',
      'scientificName': 'batatus',
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 15,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'location': GeoPoint(12.5, 34.5),
      'imageUrl': '321',
      'plantSpeciesId': 'specie2',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie2').set({
      'commonName': 'cebola',
      'scientificName': 'cebolus',
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 8, 7);
    expect(mapFetcher.getPlantFindings().length, 1);
    expect(
      mapFetcher.getPlantFindings().entries.first.key.commonName,
      'batata',
    );
    expect(
      mapFetcher.getPlantFindings().entries.first.value.first.location,
      LatLng(12, 34),
    );
  });

  test('fetch will fetch findings on lower zoom another user', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 1,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'location': GeoPoint(12, 34),
      'imageUrl': '123',
      'plantSpeciesId': 'specie1',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie1').set({
      'commonName': 'batata',
      'scientificName': 'batatus',
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 15,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'location': GeoPoint(12.5, 34.5),
      'imageUrl': '321',
      'plantSpeciesId': 'specie2',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie2').set({
      'commonName': 'cebola',
      'scientificName': 'cebolus',
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);
    mapFetcher.setUsername('321');

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 8, 7);
    expect(mapFetcher.getPlantFindings().length, 1);
    expect(
      mapFetcher.getPlantFindings().entries.first.key.commonName,
      'cebola',
    );
    expect(
      mapFetcher.getPlantFindings().entries.first.value.first.location,
      LatLng(12.5, 34.5),
    );
  });

  test(
    'fetch will fetch findings on cluster zoom level if amount is low for other user',
    () async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('users').add({
        'uid': 'user123',
        'username': '123',
      });
      await fakeFirestore.collection('users').add({
        'uid': 'user321',
        'username': '321',
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'location': GeoPoint(12, 34),
        'imageUrl': '123',
        'plantSpeciesId': 'specie1',
      });

      await fakeFirestore.collection('plantSpecies').doc('specie1').set({
        'commonName': 'batata',
        'scientificName': 'batatus',
      });

      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'location': GeoPoint(12.5, 34.5),
        'imageUrl': '321',
        'plantSpeciesId': 'specie2',
      });
      await fakeFirestore.collection('plantSpecies').doc('specie2').set({
        'commonName': 'cebola',
        'scientificName': 'cebolus',
      });

      final mapFetcher = MapFetcher('', 'user123', fakeFirestore);
      mapFetcher.setUsername('321');

      final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
      await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
      expect(mapFetcher.getFindingsInsideClusters().length, 1);
      expect(
        mapFetcher.getFindingsInsideClusters().entries.first.key.commonName,
        'cebola',
      );
      expect(
        mapFetcher
            .getFindingsInsideClusters()
            .entries
            .first
            .value
            .first
            .location,
        LatLng(12.5, 34.5),
      );
    },
  );

  test(
    'fetch will fetch findings on cluster zoom level if amount is low for current user',
    () async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('users').add({
        'uid': 'user123',
        'username': '123',
      });
      await fakeFirestore.collection('users').add({
        'uid': 'user321',
        'username': '321',
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'location': GeoPoint(12, 34),
        'imageUrl': '123',
        'plantSpeciesId': 'specie1',
      });

      await fakeFirestore.collection('plantSpecies').doc('specie1').set({
        'commonName': 'batata',
        'scientificName': 'batatus',
      });

      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'location': GeoPoint(12.5, 34.5),
        'imageUrl': '321',
        'plantSpeciesId': 'specie2',
      });
      await fakeFirestore.collection('plantSpecies').doc('specie2').set({
        'commonName': 'cebola',
        'scientificName': 'cebolus',
      });

      final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

      final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
      await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
      expect(mapFetcher.getFindingsInsideClusters().length, 1);
      expect(
        mapFetcher.getFindingsInsideClusters().entries.first.key.commonName,
        'batata',
      );
      expect(
        mapFetcher
            .getFindingsInsideClusters()
            .entries
            .first
            .value
            .first
            .location,
        LatLng(12, 34),
      );
    },
  );

  test('fetch will fetch cluster if amount is high', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 10,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'location': GeoPoint(12, 34),
      'imageUrl': '123',
      'plantSpeciesId': 'specie1',
    });

    await fakeFirestore.collection('plantSpecies').doc('specie1').set({
      'commonName': 'batata',
      'scientificName': 'batatus',
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 1,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'location': GeoPoint(12.5, 34.5),
      'imageUrl': '321',
      'plantSpeciesId': 'specie2',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie2').set({
      'commonName': 'cebola',
      'scientificName': 'cebolus',
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
    expect(mapFetcher.getFindingsInsideClusters().length, 0);
    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.location, LatLng(12, 34));
  });

  test('fetch will fetch cluster if amount is high', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 10,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'location': GeoPoint(12, 34),
      'imageUrl': '123',
      'plantSpeciesId': 'specie1',
    });

    await fakeFirestore.collection('plantSpecies').doc('specie1').set({
      'commonName': 'batata',
      'scientificName': 'batatus',
    });

    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'amount': 1,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user321',
      'lat': 12.5,
      'lng': 34.5,
      'location': GeoPoint(12.5, 34.5),
      'imageUrl': '321',
      'plantSpeciesId': 'specie2',
    });
    await fakeFirestore.collection('plantSpecies').doc('specie2').set({
      'commonName': 'cebola',
      'scientificName': 'cebolus',
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
    expect(mapFetcher.getFindingsInsideClusters().length, 0);
    expect(mapFetcher.getClusters().length, 1);
    expect(mapFetcher.getClusters().first.location, LatLng(12, 34));
  });

  test(
    'fetch will ignore far cluster fetch individual pins on clusters with amount too low and fetch clusters with high amount for current user',
    () async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('users').add({
        'uid': 'user123',
        'username': '123',
      });
      await fakeFirestore.collection('users').add({
        'uid': 'user321',
        'username': '321',
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 13.0,
        'lng': 35.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 89.0,
        'lng': 89.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'location': GeoPoint(12, 34),
        'imageUrl': '123',
        'plantSpeciesId': 'specie1',
      });

      await fakeFirestore.collection('plantSpecies').doc('specie1').set({
        'commonName': 'batata',
        'scientificName': 'batatus',
      });

      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'location': GeoPoint(12.5, 34.5),
        'imageUrl': '321',
        'plantSpeciesId': 'specie2',
      });
      await fakeFirestore.collection('plantSpecies').doc('specie2').set({
        'commonName': 'cebola',
        'scientificName': 'cebolus',
      });

      final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

      final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
      await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
      expect(mapFetcher.getFindingsInsideClusters().length, 1);
      expect(
        mapFetcher.getFindingsInsideClusters().entries.first.key.commonName,
        "batata",
      );
      expect(
        mapFetcher
            .getFindingsInsideClusters()
            .entries
            .first
            .value
            .first
            .location,
        LatLng(12, 34),
      );
      expect(mapFetcher.getClusters().length, 1);
      expect(mapFetcher.getClusters().first.location, LatLng(13, 35));
    },
  );

  test(
    'fetch will ignore far cluster fetch individual pins on clusters with amount too low and fetch clusters with high amount for other user',
    () async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('users').add({
        'uid': 'user123',
        'username': '123',
      });
      await fakeFirestore.collection('users').add({
        'uid': 'user321',
        'username': '321',
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 13.0,
        'lng': 35.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user123',
        'lat': 89.0,
        'lng': 89.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user123',
        'lat': 12.0,
        'lng': 34.0,
        'location': GeoPoint(12, 34),
        'imageUrl': '123',
        'plantSpeciesId': 'specie1',
      });

      await fakeFirestore.collection('plantSpecies').doc('specie1').set({
        'commonName': 'batata',
        'scientificName': 'batatus',
      });

      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'amount': 1,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 11.5,
        'lng': 33.5,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 11.0,
        'lng': 33.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindingClusters').add({
        'userId': 'user321',
        'lat': 89.0,
        'lng': 89.0,
        'amount': 10,
      });
      await fakeFirestore.collection('plantFindings').add({
        'userId': 'user321',
        'lat': 12.5,
        'lng': 34.5,
        'location': GeoPoint(12.5, 34.5),
        'imageUrl': '321',
        'plantSpeciesId': 'specie2',
      });
      await fakeFirestore.collection('plantSpecies').doc('specie2').set({
        'commonName': 'cebola',
        'scientificName': 'cebolus',
      });

      final mapFetcher = MapFetcher('', 'user123', fakeFirestore);
      mapFetcher.setUsername('321');

      final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
      await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 5, 7);
      expect(mapFetcher.getFindingsInsideClusters().length, 1);
      expect(
        mapFetcher.getFindingsInsideClusters().entries.first.key.commonName,
        "cebola",
      );
      expect(
        mapFetcher
            .getFindingsInsideClusters()
            .entries
            .first
            .value
            .first
            .location,
        LatLng(12.5, 34.5),
      );
      expect(mapFetcher.getClusters().length, 2);
      expect(mapFetcher.getClusters().first.location, LatLng(11.5, 33.5));
    },
  );

  test('fetch will get findings with same specie for current user', () async {
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('users').add({
      'uid': 'user123',
      'username': '123',
    });
    await fakeFirestore.collection('users').add({
      'uid': 'user321',
      'username': '321',
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'amount': 1,
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 13.0,
      'lng': 35.0,
      'amount': 10,
    });
    await fakeFirestore.collection('plantFindingClusters').add({
      'userId': 'user123',
      'lat': 89.0,
      'lng': 89.0,
      'amount': 10,
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.0,
      'lng': 34.0,
      'location': GeoPoint(12, 34),
      'imageUrl': '123',
      'plantSpeciesId': 'specie1',
    });
    await fakeFirestore.collection('plantFindings').add({
      'userId': 'user123',
      'lat': 12.5,
      'lng': 34.5,
      'location': GeoPoint(12.5, 34.5),
      'imageUrl': '111',
      'plantSpeciesId': 'specie1',
    });

    await fakeFirestore.collection('plantSpecies').doc('specie1').set({
      'commonName': 'batata',
      'scientificName': 'batatus',
    });

    final mapFetcher = MapFetcher('', 'user123', fakeFirestore);

    final bounds = LatLngBounds(LatLng(10.0, 30.0), LatLng(14.0, 36.0));
    await mapFetcher.fetch(bounds, LatLng(12.0, 33.0), 8, 7);
    expect(mapFetcher.getPlantFindings().entries.length, 1);
    expect(
      mapFetcher.getPlantFindings().entries.first.key.commonName,
      "batata",
    );
    expect(mapFetcher.getPlantFindings().entries.first.value.length, 2);
    expect(
      mapFetcher.getPlantFindings().entries.first.value[0].location,
      LatLng(12, 34),
    );
    expect(
      mapFetcher.getPlantFindings().entries.first.value[1].location,
      LatLng(12.5, 34.5),
    );
  });
}
