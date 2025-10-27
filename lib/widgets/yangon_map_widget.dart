import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../models/yangon_boundary.dart';
import '../screens/validation_screen.dart';

/// Widget for displaying Yangon boundary on Google Maps
class YangonMapWidget extends StatefulWidget {
  const YangonMapWidget({super.key});

  @override
  State<YangonMapWidget> createState() => _YangonMapWidgetState();
}

class _YangonMapWidgetState extends State<YangonMapWidget> {
  GoogleMapController? _mapController;
  Set<Polygon> _polygons = {};

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MapBloc, MapState>(
      listener: (context, state) {
        if (state is MapLoaded) {
          _updatePolygons(state.boundary, state.isPolygonVisible);
          _centerMapOnBoundary(state.boundary);
        } else if (state is MapError) {
          _showErrorSnackBar(state.error);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Yangon Boundary Map'),
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
            actions: [
              if (state is MapLoaded)
                IconButton(
                  icon: Icon(
                    state.isPolygonVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    context.read<MapBloc>().add(
                      const TogglePolygonVisibility(),
                    );
                  },
                  tooltip: state.isPolygonVisible
                      ? 'Hide Polygons'
                      : 'Show Polygons',
                ),
              IconButton(
                icon: const Icon(Icons.analytics),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ValidationScreen(),
                    ),
                  );
                },
                tooltip: 'Data Analysis',
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context.read<MapBloc>().add(const LoadYangonBoundary());
                },
                tooltip: 'Reload Data',
              ),
            ],
          ),
          body: _buildMapContent(state),
          floatingActionButton: _buildFloatingActionButtons(state),
        );
      },
    );
  }

  Widget _buildMapContent(MapState state) {
    if (state is MapLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading Yangon boundary data...'),
          ],
        ),
      );
    }

    if (state is MapError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: ${state.error}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<MapBloc>().add(const LoadYangonBoundary());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is MapLoaded) {
      return GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(16.8661, 96.1951), // Yangon center
          zoom: 10,
        ),
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
        polygons: _polygons,
        mapType: MapType.normal,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        mapToolbarEnabled: true,
      );
    }

    return const Center(
      child: Text('Tap the refresh button to load Yangon boundary data'),
    );
  }

  Widget _buildFloatingActionButtons(MapState state) {
    if (state is! MapLoaded) return const SizedBox.shrink();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: "validate",
          onPressed: () {
            context.read<MapBloc>().add(const ValidateBoundaryData());
          },
          tooltip: 'Validate Data',
          child: const Icon(Icons.check_circle),
        ),
        const SizedBox(height: 8),
        FloatingActionButton(
          heroTag: "statistics",
          onPressed: () {
            context.read<MapBloc>().add(const GetBoundaryStatistics());
            _showStatisticsDialog(state);
          },
          tooltip: 'Show Statistics',
          child: const Icon(Icons.analytics),
        ),
        const SizedBox(height: 8),
        FloatingActionButton(
          heroTag: "center",
          onPressed: () {
            _centerMapOnBoundary((state as MapLoaded).boundary);
          },
          tooltip: 'Center Map',
          child: const Icon(Icons.center_focus_strong),
        ),
      ],
    );
  }

  void _updatePolygons(YangonBoundary boundary, bool isVisible) {
    if (!isVisible) {
      setState(() {
        _polygons.clear();
      });
      return;
    }

    final polygons = <Polygon>{};

    for (int i = 0; i < boundary.geometry.polygons.length; i++) {
      final polygon = boundary.geometry.polygons[i];
      final points = polygon.coordinates
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      polygons.add(
        Polygon(
          polygonId: PolygonId('yangon_polygon_$i'),
          points: points,
          fillColor: Colors.blue.withValues(alpha: 0.3),
          strokeColor: Colors.blue,
          strokeWidth: 2,
        ),
      );
    }

    setState(() {
      _polygons = polygons;
    });
  }

  void _centerMapOnBoundary(YangonBoundary boundary) {
    if (_mapController == null) return;

    final boundingBox = boundary.getBoundingBox();

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            boundingBox['minLatitude']!,
            boundingBox['minLongitude']!,
          ),
          northeast: LatLng(
            boundingBox['maxLatitude']!,
            boundingBox['maxLongitude']!,
          ),
        ),
        100.0, // padding
      ),
    );
  }

  void _showErrorSnackBar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: () {
            context.read<MapBloc>().add(const LoadYangonBoundary());
          },
        ),
      ),
    );
  }

  void _showStatisticsDialog(MapLoaded state) {
    final statistics = state.statistics;
    if (statistics == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yangon Boundary Statistics'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatItem('State', statistics['state']?.toString() ?? 'N/A'),
              _buildStatItem(
                'Object ID',
                statistics['objectId']?.toString() ?? 'N/A',
              ),
              _buildStatItem(
                'Total Polygons',
                statistics['totalPolygons']?.toString() ?? 'N/A',
              ),
              _buildStatItem(
                'Total Points',
                statistics['totalPoints']?.toString() ?? 'N/A',
              ),
              const Divider(),
              const Text(
                'Center Point:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildStatItem(
                'Latitude',
                statistics['centerPoint']?['latitude']?.toStringAsFixed(6) ??
                    'N/A',
              ),
              _buildStatItem(
                'Longitude',
                statistics['centerPoint']?['longitude']?.toStringAsFixed(6) ??
                    'N/A',
              ),
              const Divider(),
              const Text(
                'Bounding Box:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildStatItem(
                'Min Lat',
                statistics['boundingBox']?['minLatitude']?.toStringAsFixed(6) ??
                    'N/A',
              ),
              _buildStatItem(
                'Max Lat',
                statistics['boundingBox']?['maxLatitude']?.toStringAsFixed(6) ??
                    'N/A',
              ),
              _buildStatItem(
                'Min Lng',
                statistics['boundingBox']?['minLongitude']?.toStringAsFixed(
                      6,
                    ) ??
                    'N/A',
              ),
              _buildStatItem(
                'Max Lng',
                statistics['boundingBox']?['maxLongitude']?.toStringAsFixed(
                      6,
                    ) ??
                    'N/A',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
