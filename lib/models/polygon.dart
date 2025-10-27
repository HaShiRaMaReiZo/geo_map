import 'package:equatable/equatable.dart';
import 'geo_point.dart';

/// Represents a polygon with its boundary points
class Polygon extends Equatable {
  final List<GeoPoint> coordinates;
  final String? id;
  final String? name;

  const Polygon({required this.coordinates, this.id, this.name});

  factory Polygon.fromList(List<List<dynamic>> coordinates) {
    return Polygon(
      coordinates: coordinates
          .map((coord) => GeoPoint.fromList(coord))
          .toList(),
    );
  }

  factory Polygon.fromGeoJson(Map<String, dynamic> geoJson) {
    final coordinates = geoJson['coordinates'] as List<dynamic>;
    final polygonCoords = coordinates[0] as List<dynamic>;

    return Polygon(
      coordinates: polygonCoords
          .map((coord) => GeoPoint.fromList(coord as List<dynamic>))
          .toList(),
    );
  }

  List<List<double>> toCoordinateList() {
    return coordinates.map((point) => point.toList()).toList();
  }

  Map<String, dynamic> toJson() => {
    'coordinates': coordinates.map((point) => point.toList()).toList(),
    'id': id,
    'name': name,
  };

  factory Polygon.fromJson(Map<String, dynamic> json) => Polygon(
    coordinates: (json['coordinates'] as List<dynamic>)
        .map((coord) => GeoPoint.fromList(coord as List<dynamic>))
        .toList(),
    id: json['id'],
    name: json['name'],
  );

  @override
  List<Object?> get props => [coordinates, id, name];

  @override
  String toString() =>
      'Polygon(id: $id, name: $name, coordinates: ${coordinates.length} points)';
}
