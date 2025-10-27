import 'package:flutter_bloc/flutter_bloc.dart';
import 'map_event.dart';
import 'map_state.dart';
import '../services/yangon_data_service.dart';

/// BLoC for managing map state and Yangon boundary data
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc() : super(const MapInitial()) {
    on<LoadYangonBoundary>(_onLoadYangonBoundary);
    on<ValidateBoundaryData>(_onValidateBoundaryData);
    on<GetBoundaryStatistics>(_onGetBoundaryStatistics);
    on<CenterMapOnBoundary>(_onCenterMapOnBoundary);
    on<TogglePolygonVisibility>(_onTogglePolygonVisibility);
    on<MapErrorOccurred>(_onMapErrorOccurred);
  }

  /// Load Yangon boundary data from assets
  Future<void> _onLoadYangonBoundary(
    LoadYangonBoundary event,
    Emitter<MapState> emit,
  ) async {
    try {
      emit(const MapLoading());

      final boundary = await YangonDataService.loadYangonBoundary();

      emit(MapLoaded(boundary: boundary, isPolygonVisible: true));
    } catch (e) {
      emit(MapError(error: e.toString()));
    }
  }

  /// Validate the loaded boundary data
  Future<void> _onValidateBoundaryData(
    ValidateBoundaryData event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) {
      emit(const MapError(error: 'No boundary data loaded to validate'));
      return;
    }

    final currentState = state as MapLoaded;
    final boundary = currentState.boundary;

    try {
      final isValid = YangonDataService.validateBoundaryData(boundary);
      final validationMessage = isValid
          ? 'Boundary data is valid'
          : 'Boundary data validation failed';

      emit(
        MapValidated(
          boundary: boundary,
          isValid: isValid,
          validationMessage: validationMessage,
        ),
      );
    } catch (e) {
      emit(MapError(error: 'Validation error: $e', boundary: boundary));
    }
  }

  /// Get statistics about the boundary data
  Future<void> _onGetBoundaryStatistics(
    GetBoundaryStatistics event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) {
      emit(const MapError(error: 'No boundary data loaded to get statistics'));
      return;
    }

    final currentState = state as MapLoaded;
    final boundary = currentState.boundary;

    try {
      final statistics = YangonDataService.getBoundaryStatistics(boundary);

      emit(currentState.copyWith(statistics: statistics));
    } catch (e) {
      emit(MapError(error: 'Failed to get statistics: $e', boundary: boundary));
    }
  }

  /// Center map on boundary (this would typically trigger UI updates)
  Future<void> _onCenterMapOnBoundary(
    CenterMapOnBoundary event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) {
      emit(const MapError(error: 'No boundary data loaded to center map'));
      return;
    }

    final currentState = state as MapLoaded;
    // This event would typically be handled by the UI layer
    // to center the map on the boundary's center point
    emit(currentState);
  }

  /// Toggle polygon visibility
  Future<void> _onTogglePolygonVisibility(
    TogglePolygonVisibility event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapLoaded) {
      emit(
        const MapError(error: 'No boundary data loaded to toggle visibility'),
      );
      return;
    }

    final currentState = state as MapLoaded;
    emit(
      currentState.copyWith(isPolygonVisible: !currentState.isPolygonVisible),
    );
  }

  /// Handle map errors
  void _onMapErrorOccurred(MapErrorOccurred event, Emitter<MapState> emit) {
    emit(MapError(error: event.error));
  }
}
