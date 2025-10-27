import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/yangon_boundary.dart';

/// Service for loading and managing Yangon boundary data
class YangonDataService {
  static const String _dataPath = 'assets/yangon_polygon_data.json';

  /// Load Yangon boundary data from assets
  static Future<YangonBoundary> loadYangonBoundary() async {
    try {
      final String jsonString = await rootBundle.loadString(_dataPath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      return YangonBoundary.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to load Yangon boundary data: $e');
    }
  }

  /// Validate the loaded data
  static bool validateBoundaryData(YangonBoundary boundary) {
    if (boundary.geometry.polygons.isEmpty) {
      return false;
    }

    // Check if all polygons have valid coordinates
    for (final polygon in boundary.geometry.polygons) {
      if (polygon.coordinates.length < 3) {
        return false; // A polygon needs at least 3 points
      }

      // Validate coordinate ranges (rough bounds for Myanmar)
      for (final point in polygon.coordinates) {
        if (point.latitude < 9.0 ||
            point.latitude > 18.0 ||
            point.longitude < 92.0 ||
            point.longitude > 101.0) {
          return false;
        }
      }
    }

    return true;
  }

  /// Get statistics about the boundary data
  static Map<String, dynamic> getBoundaryStatistics(YangonBoundary boundary) {
    final centerPoint = boundary.getCenterPoint();
    final boundingBox = boundary.getBoundingBox();

    return {
      'totalPolygons': boundary.geometry.polygons.length,
      'totalPoints': boundary.geometry.totalPoints,
      'centerPoint': centerPoint,
      'boundingBox': boundingBox,
      'state': boundary.state,
      'objectId': boundary.objectId,
    };
  }
}
