import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/location_service.dart';
import '../../services/map_service.dart';
import '../../services/pricing_service.dart';
import '../../models/location.dart' as app_location;
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import 'booking_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  final MapService _mapService = MapService();
  final PricingService _pricingService = PricingService();

  app_location.Location? _currentLocation;
  app_location.Location? _pickupLocation;
  app_location.Location? _dropoffLocation;
  
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  
  bool _isLoadingLocation = true;
  bool _isCalculatingRoute = false;
  
  Map<String, dynamic>? _routeInfo;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (location != null) {
        setState(() {
          _currentLocation = location;
          _pickupLocation = location;
          _isLoadingLocation = false;
        });
        
        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(location.latitude, location.longitude),
            ),
          );
        }
      }
    } catch (e) {
      print('Error getting current location: $e');
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_currentLocation != null) {
      controller.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
        ),
      );
    }
  }

  void _onMapTapped(LatLng position) async {
    if (_pickupLocation == null) {
      // Set pickup location
      final address = await _locationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      
      setState(() {
        _pickupLocation = app_location.Location(
          latitude: position.latitude,
          longitude: position.longitude,
          address: address,
        );
        _updateMarkers();
      });
    } else if (_dropoffLocation == null) {
      // Set dropoff location
      final address = await _locationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      
      setState(() {
        _dropoffLocation = app_location.Location(
          latitude: position.latitude,
          longitude: position.longitude,
          address: address,
        );
        _updateMarkers();
      });
      
      // Calculate route
      _calculateRoute();
    }
  }

  void _updateMarkers() {
    Set<Marker> markers = {};
    
    if (_pickupLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(_pickupLocation!.latitude, _pickupLocation!.longitude),
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: _pickupLocation!.address ?? 'Pickup Point',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }
    
    if (_dropoffLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('dropoff'),
          position: LatLng(_dropoffLocation!.latitude, _dropoffLocation!.longitude),
          infoWindow: InfoWindow(
            title: 'Drop-off Location',
            snippet: _dropoffLocation!.address ?? 'Drop-off Point',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }
    
    setState(() {
      _markers = markers;
    });
  }

  Future<void> _calculateRoute() async {
    if (_pickupLocation == null || _dropoffLocation == null) return;
    
    setState(() {
      _isCalculatingRoute = true;
    });
    
    try {
      final routeInfo = await _mapService.getDirections(
        _pickupLocation!,
        _dropoffLocation!,
      );
      
      if (routeInfo.isNotEmpty) {
        final polylinePoints = _mapService.decodePolyline(routeInfo['polyline']);
        final polylines = _mapService.createPolylines(polylinePoints);
        
        setState(() {
          _polylines = polylines;
          _routeInfo = routeInfo;
        });
        
        // Adjust camera to show both locations
        if (_mapController != null) {
          final cameraPosition = _mapService.calculateCameraPosition(
            _pickupLocation!,
            _dropoffLocation!,
          );
          
          _mapController!.animateCamera(
            CameraUpdate.newCameraPosition(cameraPosition),
          );
        }
      }
    } catch (e) {
      print('Error calculating route: $e');
    } finally {
      setState(() {
        _isCalculatingRoute = false;
      });
    }
  }

  void _resetLocations() {
    setState(() {
      _pickupLocation = _currentLocation;
      _dropoffLocation = null;
      _markers.clear();
      _polylines.clear();
      _routeInfo = null;
    });
    _updateMarkers();
  }

  void _proceedToBooking() {
    if (_pickupLocation != null && _dropoffLocation != null && _routeInfo != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BookingScreen(
            pickupLocation: _pickupLocation!,
            dropoffLocation: _dropoffLocation!,
            routeInfo: _routeInfo!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        title: const Text(
          'Select Locations',
          style: TextStyle(color: AppConstants.onPrimaryColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.onPrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppConstants.onPrimaryColor),
            onPressed: _resetLocations,
          ),
        ],
      ),
      body: _isLoadingLocation
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              children: [
                GoogleMap(
                  onMapCreated: _onMapCreated,
                  onTap: _onMapTapped,
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation != null
                        ? LatLng(_currentLocation!.latitude, _currentLocation!.longitude)
                        : const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
                    zoom: AppConstants.defaultZoom,
                  ),
                  markers: _markers,
                  polylines: _polylines,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: false,
                ),
                
                // Instructions Panel
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_pickupLocation == null)
                            const Text(
                              'Tap on the map to set pickup location',
                              style: AppConstants.bodyStyle,
                            )
                          else if (_dropoffLocation == null)
                            const Text(
                              'Tap on the map to set drop-off location',
                              style: AppConstants.bodyStyle,
                            )
                          else if (_isCalculatingRoute)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: AppConstants.smallSpacing),
                                Text('Calculating route...', style: AppConstants.bodyStyle),
                              ],
                            )
                          else if (_routeInfo != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Route: ${_routeInfo!['distance'].toStringAsFixed(1)} km • ${(_routeInfo!['duration'] as double).round()} min',
                                  style: AppConstants.bodyStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.smallSpacing),
                                CustomButton(
                                  text: 'Continue to Booking',
                                  onPressed: _proceedToBooking,
                                  height: 40,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
