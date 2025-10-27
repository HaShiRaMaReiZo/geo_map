import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../services/validation_service.dart';
import '../models/yangon_boundary.dart';

/// Screen for displaying detailed validation results and data analysis
class ValidationScreen extends StatelessWidget {
  const ValidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Validation & Analysis'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          if (state is MapLoaded) {
            return _buildValidationContent(context, state.boundary);
          } else if (state is MapValidated) {
            return _buildValidationResults(context, state);
          } else if (state is MapError) {
            return _buildErrorContent(context, state.error);
          } else {
            return const Center(
              child: Text('Load boundary data first to perform validation'),
            );
          }
        },
      ),
    );
  }

  Widget _buildValidationContent(
    BuildContext context,
    YangonBoundary boundary,
  ) {
    final validationResult = ValidationService.validateYangonBoundary(boundary);
    final qualityMetrics = ValidationService.getDataQualityMetrics(boundary);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValidationCard(validationResult),
          const SizedBox(height: 16),
          _buildQualityMetricsCard(qualityMetrics),
          const SizedBox(height: 16),
          _buildBoundaryInfoCard(boundary),
          const SizedBox(height: 16),
          _buildActionsCard(context, boundary),
        ],
      ),
    );
  }

  Widget _buildValidationResults(BuildContext context, MapValidated state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        state.isValid ? Icons.check_circle : Icons.error,
                        color: state.isValid ? Colors.green : Colors.red,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.isValid
                              ? 'Validation Passed'
                              : 'Validation Failed',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: state.isValid ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (state.validationMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(state.validationMessage!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Back to Map'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error: $error',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Back to Map'),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationCard(ValidationResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.isValid ? Icons.check_circle : Icons.error,
                  color: result.isValid ? Colors.green : Colors.red,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.isValid
                        ? 'Data Validation Passed'
                        : 'Data Validation Failed',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: result.isValid ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            if (result.errors.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Issues Found:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...result.errors.map(
                (error) => Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: Colors.red)),
                      Expanded(child: Text(error)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQualityMetricsCard(DataQualityMetrics metrics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Quality Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildMetricRow('Total Points', metrics.totalPoints.toString()),
            _buildMetricRow('Valid Points', metrics.validPoints.toString()),
            _buildMetricRow(
              'Duplicate Points',
              metrics.duplicatePoints.toString(),
            ),
            _buildMetricRow(
              'Quality Score',
              '${(metrics.qualityScore * 100).toStringAsFixed(1)}%',
              color: _getQualityColor(metrics.qualityScore),
            ),
            const SizedBox(height: 12),
            const Text(
              'Bounding Box:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            _buildMetricRow(
              'Min Lat',
              metrics.boundingBox['minLatitude']!.toStringAsFixed(6),
            ),
            _buildMetricRow(
              'Max Lat',
              metrics.boundingBox['maxLatitude']!.toStringAsFixed(6),
            ),
            _buildMetricRow(
              'Min Lng',
              metrics.boundingBox['minLongitude']!.toStringAsFixed(6),
            ),
            _buildMetricRow(
              'Max Lng',
              metrics.boundingBox['maxLongitude']!.toStringAsFixed(6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoundaryInfoCard(YangonBoundary boundary) {
    final centerPoint = boundary.getCenterPoint();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Boundary Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildMetricRow('State', boundary.state),
            _buildMetricRow('Object ID', boundary.objectId.toString()),
            _buildMetricRow(
              'Total Polygons',
              boundary.geometry.polygons.length.toString(),
            ),
            _buildMetricRow(
              'Total Points',
              boundary.geometry.totalPoints.toString(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Center Point:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            _buildMetricRow(
              'Latitude',
              centerPoint['latitude']!.toStringAsFixed(6),
            ),
            _buildMetricRow(
              'Longitude',
              centerPoint['longitude']!.toStringAsFixed(6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, YangonBoundary boundary) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<MapBloc>().add(const ValidateBoundaryData());
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Re-validate Data'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<MapBloc>().add(const GetBoundaryStatistics());
                },
                icon: const Icon(Icons.analytics),
                label: const Text('Get Statistics'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.map),
                label: const Text('Back to Map'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Color _getQualityColor(double score) {
    if (score >= 0.9) return Colors.green;
    if (score >= 0.7) return Colors.orange;
    return Colors.red;
  }
}
