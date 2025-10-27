import 'package:equatable/equatable.dart';
import 'polygon.dart';

/// Represents a MultiPolygon containing multiple polygons
class MultiPolygon extends Equatable {
  final List<Polygon> polygons;
  final String? id;
  final String? name;

  const MultiPolygon({required this.polygons, this.id, this.name});

  factory MultiPolygon.fromGeoJson(Map<String, dynamic> geoJson) {
    final coordinates = geoJson['coordinates'] as List<dynamic>;

    final polygons = <Polygon>[];

    // Handle MultiPolygon structure: coordinates is a list of polygons
    for (final polygonGroup in coordinates) {
      if (polygonGroup is List<dynamic>) {
        // Each polygonGroup is a list of rings (exterior + holes)
        for (final ring in polygonGroup) {
          if (ring is List<dynamic>) {
            // Convert ring to List<List<dynamic>> format expected by Polygon.fromList
            final ringCoords = ring
                .map((coord) => coord as List<dynamic>)
                .toList();
            polygons.add(Polygon.fromList(ringCoords));
          }
        }
      }
    }

    return MultiPolygon(polygons: polygons);
  }

  factory MultiPolygon.fromJson(Map<String, dynamic> json) => MultiPolygon(
    polygons: (json['polygons'] as List<dynamic>)
        .map((polygon) => Polygon.fromJson(polygon as Map<String, dynamic>))
        .toList(),
    id: json['id'],
    name: json['name'],
  );

  Map<String, dynamic> toJson() => {
    'polygons': polygons.map((polygon) => polygon.toJson()).toList(),
    'id': id,
    'name': name,
  };

  /// Get all coordinates from all polygons
  List<List<List<double>>> getAllCoordinates() {
    return polygons.map((polygon) => polygon.toCoordinateList()).toList();
  }

  /// Get the total number of points across all polygons
  int get totalPoints {
    return polygons.fold(0, (sum, polygon) => sum + polygon.coordinates.length);
  }

  @override
  List<Object?> get props => [polygons, id, name];

  @override
  String toString() =>
      'MultiPolygon(id: $id, name: $name, polygons: ${polygons.length}, totalPoints: $totalPoints)';
}
