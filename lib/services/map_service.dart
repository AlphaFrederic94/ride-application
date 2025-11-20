import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/location.dart' as app_location;

class MapService {
  static final MapService _instance = MapService._internal();
  factory MapService() => _instance;
  MapService._internal();

  // Replace this with your actual Google Maps API key
  static const String _apiKey = 'AIzaSyBjzZHbqt0sY-_McuXh1DFEGI8rHUwibNo';

  Future<Map<String, dynamic>> getDirections(
    app_location.Location origin,
    app_location.Location destination,
  ) async {
    final String url = 'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=${origin.latitude},${origin.longitude}&'
        'destination=${destination.latitude},${destination.longitude}&'
        'key=$_apiKey';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          return {
            'distance': leg['distance']['value'] / 1000.0, // Convert to km
            'duration': leg['duration']['value'] / 60, // Convert to minutes
            'polyline': route['overview_polyline']['points'],
            'steps': leg['steps'],
          };
        }
      }
    } catch (e) {
      print('Error getting directions: $e');
    }

    return {};
  }

  List<LatLng> decodePolyline(String polyline) {
    PolylinePoints polylinePoints = PolylinePoints();
    List<PointLatLng> result = polylinePoints.decodePolyline(polyline);

    return result.map((point) => LatLng(point.latitude, point.longitude)).toList();
  }

  Set<Polyline> createPolylines(List<LatLng> polylineCoordinates) {
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: polylineCoordinates,
        color: const Color(0xFF2196F3),
        width: 5,
        patterns: [],
      ),
    };
  }

  Set<Marker> createMarkers(
    app_location.Location pickup,
    app_location.Location dropoff,
  ) {
    return {
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(pickup.latitude, pickup.longitude),
        infoWindow: InfoWindow(
          title: 'Pickup Location',
          snippet: pickup.address ?? 'Pickup Point',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
      Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(dropoff.latitude, dropoff.longitude),
        infoWindow: InfoWindow(
          title: 'Drop-off Location',
          snippet: dropoff.address ?? 'Drop-off Point',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    };
  }

  CameraPosition calculateCameraPosition(
    app_location.Location pickup,
    app_location.Location dropoff,
  ) {
    double minLat = pickup.latitude < dropoff.latitude
        ? pickup.latitude
        : dropoff.latitude;
    double maxLat = pickup.latitude > dropoff.latitude
        ? pickup.latitude
        : dropoff.latitude;
    double minLng = pickup.longitude < dropoff.longitude
        ? pickup.longitude
        : dropoff.longitude;
    double maxLng = pickup.longitude > dropoff.longitude
        ? pickup.longitude
        : dropoff.longitude;

    double centerLat = (minLat + maxLat) / 2;
    double centerLng = (minLng + maxLng) / 2;

    return CameraPosition(
      target: LatLng(centerLat, centerLng),
      zoom: 12.0,
    );
  }

  Future<List<Map<String, dynamic>>> getPlacePredictions(String input) async {
    final String url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json?'
        'input=$input&'
        'key=$_apiKey';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          return List<Map<String, dynamic>>.from(data['predictions']);
        }
      }
    } catch (e) {
      print('Error getting place predictions: $e');
    }

    return [];
  }

  Future<app_location.Location?> getPlaceDetails(String placeId) async {
    final String url = 'https://maps.googleapis.com/maps/api/place/details/json?'
        'place_id=$placeId&'
        'fields=geometry,formatted_address,name&'
        'key=$_apiKey';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final result = data['result'];
          final geometry = result['geometry']['location'];

          return app_location.Location(
            latitude: geometry['lat'],
            longitude: geometry['lng'],
            address: result['formatted_address'],
            name: result['name'],
          );
        }
      }
    } catch (e) {
      print('Error getting place details: $e');
    }

    return null;
  }
}
