import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Service for interacting with OSRM routing API
class OSRMService {
  static final OSRMService _instance = OSRMService._internal();
  factory OSRMService() => _instance;
  OSRMService._internal();

  // Use public OSRM server by default
  // Can be changed to custom server if needed
  // Note: Using HTTPS for better compatibility
  static const String _baseUrl = 'https://router.project-osrm.org';
  final Dio _dio = Dio();

  /// Get route between two points using OSRM
  /// Returns list of LatLng points representing the route, or null if failed
  /// If OSRM fails, returns a straight line between the two points as fallback
  Future<List<LatLng>?> getRoute({
    required LatLng start,
    required LatLng end,
  }) async {
    try {
      // OSRM API format: /route/v1/{profile}/{coordinates}?overview=full&geometries=geojson
      // coordinates: {lon1},{lat1};{lon2},{lat2}
      final coordinates = '${start.longitude},${start.latitude};${end.longitude},${end.latitude}';
      final url = '$_baseUrl/route/v1/driving/$coordinates';

      final response = await _dio.get(
        url,
        queryParameters: {
          'overview': 'full',
          'geometries': 'geojson',
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>?;
        
        if (routes != null && routes.isNotEmpty) {
          final route = routes[0] as Map<String, dynamic>;
          final geometry = route['geometry'] as Map<String, dynamic>?;
          
          if (geometry != null) {
            final coordinates = geometry['coordinates'] as List<dynamic>?;
            if (coordinates != null) {
              // GeoJSON format: [lon, lat]
              return coordinates.map((coord) {
                final coords = coord as List<dynamic>;
                return LatLng(
                  (coords[1] as num).toDouble(), // lat
                  (coords[0] as num).toDouble(), // lon
                );
              }).toList();
            }
          }
        }
      }

      // Fallback: return straight line if OSRM fails
      debugPrint('OSRM API failed, using straight line fallback');
      return _getStraightLineRoute(start, end);
    } catch (e) {
      debugPrint('Error getting route from OSRM: $e');
      // Fallback: return straight line
      return _getStraightLineRoute(start, end);
    }
  }

  /// Generate a straight line route between two points (fallback)
  List<LatLng> _getStraightLineRoute(LatLng start, LatLng end) {
    // Generate intermediate points for smoother line
    const int numPoints = 50;
    final List<LatLng> points = [];
    
    for (int i = 0; i <= numPoints; i++) {
      final t = i / numPoints;
      final lat = start.latitude + (end.latitude - start.latitude) * t;
      final lon = start.longitude + (end.longitude - start.longitude) * t;
      points.add(LatLng(lat, lon));
    }
    
    return points;
  }
}
