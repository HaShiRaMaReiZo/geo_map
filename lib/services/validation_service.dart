import '../models/yangon_boundary.dart';
import '../models/geo_point.dart';
import '../models/polygon.dart';

/// Service for validating Yangon boundary data
class ValidationService {
  /// Myanmar's approximate geographical bounds
  static const double minLatitude = 9.0;
  static const double maxLatitude = 18.0;
  static const double minLongitude = 92.0;
  static const double maxLongitude = 101.0;

  /// Validate a single coordinate point
  static ValidationResult validateGeoPoint(GeoPoint point) {
    final errors = <String>[];

    if (point.latitude < minLatitude || point.latitude > maxLatitude) {
      errors.add(
        'Latitude ${point.latitude} is outside Myanmar bounds ($minLatitude-$maxLatitude)',
      );
    }

    if (point.longitude < minLongitude || point.longitude > maxLongitude) {
      errors.add(
        'Longitude ${point.longitude} is outside Myanmar bounds ($minLongitude-$maxLongitude)',
      );
    }

    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }

  /// Validate a polygon
  static ValidationResult validatePolygon(Polygon polygon) {
    final errors = <String>[];

    if (polygon.coordinates.length < 3) {
      errors.add(
        'Polygon must have at least 3 points (has ${polygon.coordinates.length})',
      );
    }

    // Validate each coordinate
    for (int i = 0; i < polygon.coordinates.length; i++) {
      final pointResult = validateGeoPoint(polygon.coordinates[i]);
      if (!pointResult.isValid) {
        errors.add('Point $i: ${pointResult.errors.join(', ')}');
      }
    }

    // Check for duplicate consecutive points
    for (int i = 0; i < polygon.coordinates.length - 1; i++) {
      final current = polygon.coordinates[i];
      final next = polygon.coordinates[i + 1];
      if (current.latitude == next.latitude &&
          current.longitude == next.longitude) {
        errors.add('Duplicate consecutive points at index $i and ${i + 1}');
      }
    }

    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }

  /// Validate the complete Yangon boundary
  static ValidationResult validateYangonBoundary(YangonBoundary boundary) {
    final errors = <String>[];

    if (boundary.geometry.polygons.isEmpty) {
      errors.add('Boundary must contain at least one polygon');
    }

    // Validate each polygon
    for (int i = 0; i < boundary.geometry.polygons.length; i++) {
      final polygonResult = validatePolygon(boundary.geometry.polygons[i]);
      if (!polygonResult.isValid) {
        errors.add('Polygon $i: ${polygonResult.errors.join(', ')}');
      }
    }

    // Check for reasonable total point count
    final totalPoints = boundary.geometry.totalPoints;
    if (totalPoints < 10) {
      errors.add(
        'Total point count ($totalPoints) seems too low for a city boundary',
      );
    }
    if (totalPoints > 100000) {
      errors.add(
        'Total point count ($totalPoints) seems too high for a city boundary',
      );
    }

    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }

  /// Get data quality metrics
  static DataQualityMetrics getDataQualityMetrics(YangonBoundary boundary) {
    int totalPoints = 0;
    int validPoints = 0;
    int duplicatePoints = 0;
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (final polygon in boundary.geometry.polygons) {
      totalPoints += polygon.coordinates.length;

      for (int i = 0; i < polygon.coordinates.length; i++) {
        final point = polygon.coordinates[i];

        // Check if point is valid
        final pointResult = validateGeoPoint(point);
        if (pointResult.isValid) {
          validPoints++;
        }

        // Check for duplicates
        if (i > 0) {
          final prevPoint = polygon.coordinates[i - 1];
          if (point.latitude == prevPoint.latitude &&
              point.longitude == prevPoint.longitude) {
            duplicatePoints++;
          }
        }

        // Update bounds
        minLat = minLat < point.latitude ? minLat : point.latitude;
        maxLat = maxLat > point.latitude ? maxLat : point.latitude;
        minLng = minLng < point.longitude ? minLng : point.longitude;
        maxLng = maxLng > point.longitude ? maxLng : point.longitude;
      }
    }

    return DataQualityMetrics(
      totalPoints: totalPoints,
      validPoints: validPoints,
      duplicatePoints: duplicatePoints,
      boundingBox: {
        'minLatitude': minLat,
        'maxLatitude': maxLat,
        'minLongitude': minLng,
        'maxLongitude': maxLng,
      },
      qualityScore: validPoints / totalPoints,
    );
  }
}

/// Result of a validation operation
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  const ValidationResult({required this.isValid, required this.errors});

  @override
  String toString() {
    if (isValid) {
      return 'Validation passed';
    }
    return 'Validation failed: ${errors.join(', ')}';
  }
}

/// Data quality metrics for boundary data
class DataQualityMetrics {
  final int totalPoints;
  final int validPoints;
  final int duplicatePoints;
  final Map<String, double> boundingBox;
  final double qualityScore;

  const DataQualityMetrics({
    required this.totalPoints,
    required this.validPoints,
    required this.duplicatePoints,
    required this.boundingBox,
    required this.qualityScore,
  });

  @override
  String toString() {
    return 'DataQualityMetrics(totalPoints: $totalPoints, validPoints: $validPoints, duplicatePoints: $duplicatePoints, qualityScore: ${(qualityScore * 100).toStringAsFixed(1)}%)';
  }
}
