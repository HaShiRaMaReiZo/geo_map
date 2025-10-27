import 'package:equatable/equatable.dart';
import '../models/yangon_boundary.dart';

/// Base class for all map states
abstract class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the app starts
class MapInitial extends MapState {
  const MapInitial();
}

/// State when loading boundary data
class MapLoading extends MapState {
  const MapLoading();
}

/// State when boundary data is successfully loaded
class MapLoaded extends MapState {
  final YangonBoundary boundary;
  final bool isPolygonVisible;
  final Map<String, dynamic>? statistics;

  const MapLoaded({
    required this.boundary,
    this.isPolygonVisible = true,
    this.statistics,
  });

  MapLoaded copyWith({
    YangonBoundary? boundary,
    bool? isPolygonVisible,
    Map<String, dynamic>? statistics,
  }) {
    return MapLoaded(
      boundary: boundary ?? this.boundary,
      isPolygonVisible: isPolygonVisible ?? this.isPolygonVisible,
      statistics: statistics ?? this.statistics,
    );
  }

  @override
  List<Object?> get props => [boundary, isPolygonVisible, statistics];
}

/// State when boundary data validation is complete
class MapValidated extends MapState {
  final YangonBoundary boundary;
  final bool isValid;
  final String? validationMessage;

  const MapValidated({
    required this.boundary,
    required this.isValid,
    this.validationMessage,
  });

  @override
  List<Object?> get props => [boundary, isValid, validationMessage];
}

/// State when an error occurs
class MapError extends MapState {
  final String error;
  final YangonBoundary? boundary;

  const MapError({required this.error, this.boundary});

  @override
  List<Object?> get props => [error, boundary];
}
