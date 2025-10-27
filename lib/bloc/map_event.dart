import 'package:equatable/equatable.dart';

/// Base class for all map events
abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load Yangon boundary data
class LoadYangonBoundary extends MapEvent {
  const LoadYangonBoundary();
}

/// Event to validate boundary data
class ValidateBoundaryData extends MapEvent {
  const ValidateBoundaryData();
}

/// Event to get boundary statistics
class GetBoundaryStatistics extends MapEvent {
  const GetBoundaryStatistics();
}

/// Event to center map on boundary
class CenterMapOnBoundary extends MapEvent {
  const CenterMapOnBoundary();
}

/// Event to toggle polygon visibility
class TogglePolygonVisibility extends MapEvent {
  const TogglePolygonVisibility();
}

/// Event to handle map errors
class MapErrorOccurred extends MapEvent {
  final String error;

  const MapErrorOccurred(this.error);

  @override
  List<Object?> get props => [error];
}
