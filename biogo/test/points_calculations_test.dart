import 'package:biogo/services/points_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PointsCalculations', () {
    final pointsCalculations = PointsCalculations();

    test('calculatePoints returns 10 when plant is not already identified', () {
      final points = pointsCalculations.calculatePoints(alreadyIdentified: false, timesIdentified: 0);
      expect(points, 10);
    });

    test('calculatePoints reduces points based on timesIdentified', () {
      final points = pointsCalculations.calculatePoints(alreadyIdentified: true, timesIdentified: 3);
      expect(points, 7);
    });

    test('calculatePoints returns a minimum of 1 point', () {
      final points = pointsCalculations.calculatePoints(alreadyIdentified: true, timesIdentified: 15);
      expect(points, 1);
    });

    test('calculatePoints returns 10 if timesIdentified is 0 and alreadyIdentified is true', () {
      final points = pointsCalculations.calculatePoints(alreadyIdentified: true, timesIdentified: 0);
      expect(points, 10);
    });
  });
}