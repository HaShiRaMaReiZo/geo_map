import 'package:equatable/equatable.dart';

/// Represents a geographical point with longitude and latitude
class GeoPoint extends Equatable {
  final double longitude;
  final double latitude;

  const GeoPoint({required this.longitude, required this.latitude});

  factory GeoPoint.fromList(List<dynamic> coordinates) {
    if (coordinates.length != 2) {
      throw ArgumentError(
        'Coordinates must have exactly 2 elements [longitude, latitude]',
      );
    }
    return GeoPoint(
      longitude: coordinates[0].toDouble(),
      latitude: coordinates[1].toDouble(),
    );
  }

  List<double> toList() => [longitude, latitude];

  Map<String, dynamic> toJson() => {
    'longitude': longitude,
    'latitude': latitude,
  };

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
    longitude: json['longitude']?.toDouble() ?? 0.0,
    latitude: json['latitude']?.toDouble() ?? 0.0,
  );

  @override
  List<Object?> get props => [longitude, latitude];

  @override
  String toString() => 'GeoPoint(longitude: $longitude, latitude: $latitude)';
}
