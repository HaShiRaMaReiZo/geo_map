import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'multi_polygon.dart';

/// Represents the complete Yangon boundary data
class YangonBoundary extends Equatable {
  final int objectId;
  final String state;
  final MultiPolygon geometry;
  final DateTime? lastUpdated;

  const YangonBoundary({
    required this.objectId,
    required this.state,
    required this.geometry,
    this.lastUpdated,
  });

  factory YangonBoundary.fromJson(Map<String, dynamic> json) {
    final geometryJson = json['geom'] as String;
    final geometryMap = jsonDecode(geometryJson) as Map<String, dynamic>;

    return YangonBoundary(
      objectId: json['objectid_1'] ?? 0,
      state: json['st'] ?? '',
      geometry: MultiPolygon.fromGeoJson(geometryMap),
      lastUpdated: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'objectid_1': objectId,
    'st': state,
    'geom': geometry.toJson(),
    'lastUpdated': lastUpdated?.toIso8601String(),
  };

  /// Get all polygon coordinates for map rendering
  List<List<List<double>>> getAllPolygonCoordinates() {
    return geometry.getAllCoordinates();
  }

  /// Get the center point of the boundary
  Map<String, double> getCenterPoint() {
    double totalLat = 0;
    double totalLng = 0;
    int totalPoints = 0;

    for (final polygon in geometry.polygons) {
      for (final point in polygon.coordinates) {
        totalLat += point.latitude;
        totalLng += point.longitude;
        totalPoints++;
      }
    }

    return {
      'latitude': totalLat / totalPoints,
      'longitude': totalLng / totalPoints,
    };
  }

  /// Get bounding box of the boundary
  Map<String, double> getBoundingBox() {
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (final polygon in geometry.polygons) {
      for (final point in polygon.coordinates) {
        minLat = minLat < point.latitude ? minLat : point.latitude;
        maxLat = maxLat > point.latitude ? maxLat : point.latitude;
        minLng = minLng < point.longitude ? minLng : point.longitude;
        maxLng = maxLng > point.longitude ? maxLng : point.longitude;
      }
    }

    return {
      'minLatitude': minLat,
      'maxLatitude': maxLat,
      'minLongitude': minLng,
      'maxLongitude': maxLng,
    };
  }

  @override
  List<Object?> get props => [objectId, state, geometry, lastUpdated];

  @override
  String toString() =>
      'YangonBoundary(objectId: $objectId, state: $state, polygons: ${geometry.polygons.length}, totalPoints: ${geometry.totalPoints})';
}
