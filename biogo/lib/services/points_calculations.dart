class PointsCalculations {
  /// Calculates the points a user earns for identifying a plant.
  /// 
  /// [alreadyIdentified] indicates if the user has identified the plant before.
  /// [timesIdentified] is the number of times the user has identified the plant previously.
  /// Returns the points earned.
  int calculatePoints({required bool alreadyIdentified, required int timesIdentified}) {
    if (!alreadyIdentified) {
      // If the plant has not been identified before, award full points.
      return 10;
    } else {
      // If the plant has been identified before, reduce points based on the number of times.
      // Minimum points awarded is 1.
      return (10 - timesIdentified).clamp(1, 10);
    }
  }
}