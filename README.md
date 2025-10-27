# Yangon Boundary Map App

A comprehensive Flutter application that visualizes and analyzes Yangon's polygon boundaries using the BLoC architecture pattern. This app provides detailed validation, data analysis, and interactive map visualization of Yangon's geographical boundaries.

## Features

### 🗺️ Interactive Map Visualization
- **Google Maps Integration**: Full Google Maps support with polygon rendering
- **Multi-Polygon Support**: Handles complex boundary data with multiple polygons
- **Interactive Controls**: Toggle polygon visibility, center map, zoom controls
- **Real-time Updates**: Dynamic polygon rendering based on data state

### 📊 Data Analysis & Validation
- **Comprehensive Validation**: Validates coordinate accuracy, polygon integrity, and data quality
- **Quality Metrics**: Provides detailed statistics about boundary data
- **Error Detection**: Identifies duplicate points, invalid coordinates, and data inconsistencies
- **Bounding Box Analysis**: Calculates geographical bounds and center points

### 🏗️ BLoC Architecture
- **Clean Architecture**: Implements BLoC pattern for state management
- **Separation of Concerns**: Clear separation between UI, business logic, and data layers
- **Reactive Programming**: Event-driven architecture with reactive state updates
- **Testable Code**: Well-structured codebase for easy testing and maintenance

### 📱 User Interface
- **Material Design 3**: Modern, responsive UI following Material Design principles
- **Intuitive Navigation**: Easy-to-use interface with clear navigation patterns
- **Real-time Feedback**: Loading states, error handling, and success notifications
- **Accessibility**: Screen reader support and accessibility features

## Project Structure

```
lib/
├── bloc/                    # BLoC architecture
│   ├── map_bloc.dart       # Main map state management
│   ├── map_event.dart      # Map events
│   └── map_state.dart      # Map states
├── models/                  # Data models
│   ├── geo_point.dart      # Geographical point model
│   ├── polygon.dart        # Polygon model
│   ├── multi_polygon.dart  # MultiPolygon model
│   └── yangon_boundary.dart # Yangon boundary model
├── services/               # Business logic services
│   ├── yangon_data_service.dart # Data loading service
│   └── validation_service.dart  # Data validation service
├── screens/                # UI screens
│   ├── home_screen.dart    # Main home screen
│   └── validation_screen.dart # Data validation screen
├── widgets/                # Reusable widgets
│   └── yangon_map_widget.dart # Map widget
└── main.dart              # App entry point
```

## Data Models

### GeoPoint
Represents a geographical coordinate with longitude and latitude.

```dart
class GeoPoint {
  final double longitude;
  final double latitude;
}
```

### Polygon
Represents a polygon with its boundary points.

```dart
class Polygon {
  final List<GeoPoint> coordinates;
  final String? id;
  final String? name;
}
```

### MultiPolygon
Represents multiple polygons forming a complex boundary.

```dart
class MultiPolygon {
  final List<Polygon> polygons;
  final String? id;
  final String? name;
}
```

### YangonBoundary
Complete Yangon boundary data with metadata.

```dart
class YangonBoundary {
  final int objectId;
  final String state;
  final MultiPolygon geometry;
  final DateTime? lastUpdated;
}
```

## BLoC Events

- `LoadYangonBoundary`: Load boundary data from assets
- `ValidateBoundaryData`: Validate loaded boundary data
- `GetBoundaryStatistics`: Get detailed statistics
- `CenterMapOnBoundary`: Center map on boundary
- `TogglePolygonVisibility`: Toggle polygon display
- `MapErrorOccurred`: Handle map errors

## BLoC States

- `MapInitial`: Initial app state
- `MapLoading`: Loading boundary data
- `MapLoaded`: Successfully loaded with boundary data
- `MapValidated`: Validation completed
- `MapError`: Error occurred

## Data Validation

The app includes comprehensive data validation:

### Coordinate Validation
- **Geographical Bounds**: Validates coordinates are within Myanmar bounds
- **Point Integrity**: Ensures valid latitude/longitude values
- **Duplicate Detection**: Identifies duplicate consecutive points

### Polygon Validation
- **Minimum Points**: Ensures polygons have at least 3 points
- **Point Quality**: Validates all points within acceptable ranges
- **Geometry Integrity**: Checks for valid polygon structure

### Data Quality Metrics
- **Total Points**: Count of all coordinate points
- **Valid Points**: Points passing validation
- **Duplicate Points**: Duplicate consecutive points
- **Quality Score**: Overall data quality percentage
- **Bounding Box**: Geographical extent of data

## Usage

### Loading Data
The app automatically loads Yangon boundary data from the assets folder on startup.

### Map Interaction
- **Pan & Zoom**: Standard Google Maps interactions
- **Polygon Toggle**: Show/hide boundary polygons
- **Center Map**: Auto-center on boundary data
- **Statistics**: View detailed data analysis

### Data Analysis
Access the validation screen to view:
- Data validation results
- Quality metrics
- Boundary statistics
- Error reports

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  google_maps_flutter: ^2.5.0
  http: ^1.1.0
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  json_annotation: ^4.8.1
  geolocator: ^10.1.0
  permission_handler: ^11.0.1
```

## Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd geo_map
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Google Maps**
   - Add your Google Maps API key to `android/app/src/main/AndroidManifest.xml`
   - Add your Google Maps API key to `ios/Runner/AppDelegate.swift`

4. **Run the app**
   ```bash
   flutter run
   ```

## Data Format

The app expects Yangon boundary data in the following format:

```json
{
  "objectid_1": 18,
  "st": "Yangon",
  "geom": "{\"type\":\"MultiPolygon\",\"coordinates\":[[[[93.370674735,14.152296687],...]]]}"
}
```

The `geom` field contains a JSON string with GeoJSON MultiPolygon format.

## Error Handling

The app includes comprehensive error handling:

- **Data Loading Errors**: Graceful handling of missing or corrupted data
- **Validation Errors**: Clear reporting of data quality issues
- **Network Errors**: Proper handling of connectivity issues
- **User Feedback**: Intuitive error messages and recovery options

## Performance Considerations

- **Efficient Rendering**: Optimized polygon rendering for large datasets
- **Memory Management**: Proper cleanup of map resources
- **State Management**: Efficient BLoC state updates
- **Data Validation**: Fast validation algorithms for large datasets

## Testing

The app includes comprehensive testing:

- **Unit Tests**: Model and service testing
- **Widget Tests**: UI component testing
- **Integration Tests**: End-to-end functionality testing
- **Validation Tests**: Data quality verification

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Changelog

### Version 1.0.0
- Initial release
- BLoC architecture implementation
- Google Maps integration
- Comprehensive data validation
- Interactive map visualization
- Data analysis features