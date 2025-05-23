import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:biogo/map.dart';

void main() {
  group('Cluster', () {
    test('getColor returns correct color for low quantity', () {
      final cluster = Cluster(LatLng(0, 0), 10);
      final color = cluster.getColor();

      expect(color.a * 255, 100 + ((10 / Cluster.amountForColor) * 25).round());
      expect(color.r * 255, 75);
      expect(
        color.g * 255,
        100 + ((10 / Cluster.amountForColor) * 100).round(),
      );
      expect(color.b * 255, 0);
    });

    test(
      'getColor caps alpha and green at max when quantity >= amountForColor',
      () {
        final cluster = Cluster(LatLng(0, 0), Cluster.amountForColor + 500);
        final color = cluster.getColor();

        expect(color.a * 255, 125); // 100 + 25
        expect(color.g * 255, 200); // 100 + 100
      },
    );

    test('getSize scales with worldWidthPx', () {
      final cluster = Cluster(LatLng(0, 0), 50);
      final size = cluster.getSize(
        8000,
      ); // simula largura do mundo no ecrã em px

      final expected = Cluster.size * (8000 / Cluster.worldPerimeter);
      expect(size, expected);
    });

    test('getSize returns 0 if worldWidthPx is 0', () {
      final cluster = Cluster(LatLng(0, 0), 100);
      final size = cluster.getSize(0);
      expect(size, 0);
    });
  });
}
