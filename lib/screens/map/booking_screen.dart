import 'package:flutter/material.dart';
import '../../models/location.dart' as app_location;
import '../../models/ride.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../services/pricing_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../dashboard/dashboard_screen.dart';

class BookingScreen extends StatefulWidget {
  final app_location.Location pickupLocation;
  final app_location.Location dropoffLocation;
  final Map<String, dynamic> routeInfo;

  const BookingScreen({
    Key? key,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.routeInfo,
  }) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();
  final PricingService _pricingService = PricingService();

  VehicleType _selectedVehicleType = VehicleType.economy;
  Map<VehicleType, double> _fares = {};
  bool _isLoadingFares = true;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _calculateFares();
  }

  Future<void> _calculateFares() async {
    try {
      final distance = widget.routeInfo['distance'] as double;
      final duration = (widget.routeInfo['duration'] as double).round();

      final fares = await _pricingService.calculateAllFares(
        distance: distance,
        duration: duration,
      );

      setState(() {
        _fares = fares;
        _isLoadingFares = false;
      });
    } catch (e) {
      print('Error calculating fares: $e');
      setState(() {
        _isLoadingFares = false;
      });
    }
  }

  Future<void> _bookRide() async {
    final user = _authService.currentUser;
    if (user == null) return;

    setState(() {
      _isBooking = true;
    });

    try {
      final distance = widget.routeInfo['distance'] as double;
      final duration = (widget.routeInfo['duration'] as double).round();
      final estimatedFare = _fares[_selectedVehicleType] ?? 0.0;

      final ride = Ride(
        userId: user.id!,
        pickupLocation: widget.pickupLocation,
        dropoffLocation: widget.dropoffLocation,
        vehicleType: _selectedVehicleType,
        estimatedFare: estimatedFare,
        distance: distance,
        estimatedDuration: duration,
        status: RideStatus.pending,
        createdAt: DateTime.now(),
      );

      final rideId = await _databaseService.insertRide(ride);

      if (rideId > 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.rideBooked),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate back to dashboard
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
            (route) => false,
          );
        }
      }
    } catch (e) {
      print('Error booking ride: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.errorOccurred),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        title: const Text(
          'Book Your Ride',
          style: TextStyle(color: AppConstants.onPrimaryColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.onPrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoadingFares
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.mediumSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trip Details Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trip Details',
                            style: AppConstants.subHeadingStyle,
                          ),
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          // Pickup Location
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppConstants.mediumSpacing),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pickup',
                                      style: AppConstants.captionStyle,
                                    ),
                                    Text(
                                      widget.pickupLocation.address ?? 'Unknown location',
                                      style: AppConstants.bodyStyle,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          // Dropoff Location
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppConstants.mediumSpacing),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Drop-off',
                                      style: AppConstants.captionStyle,
                                    ),
                                    Text(
                                      widget.dropoffLocation.address ?? 'Unknown location',
                                      style: AppConstants.bodyStyle,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          // Distance and Time
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Distance',
                                      style: AppConstants.captionStyle,
                                    ),
                                    Text(
                                      '${(widget.routeInfo['distance'] as double).toStringAsFixed(1)} km',
                                      style: AppConstants.bodyStyle.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Estimated Time',
                                      style: AppConstants.captionStyle,
                                    ),
                                    Text(
                                      '${(widget.routeInfo['duration'] as double).round()} min',
                                      style: AppConstants.bodyStyle.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Vehicle Selection Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Vehicle Type',
                            style: AppConstants.subHeadingStyle,
                          ),
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          ...VehicleType.values.map((vehicleType) {
                            final fare = _fares[vehicleType] ?? 0.0;
                            final isSelected = _selectedVehicleType == vehicleType;
                            final descriptions = _pricingService.getVehicleTypeDescriptions();
                            final icons = _pricingService.getVehicleTypeIcons();
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedVehicleType = vehicleType;
                                  });
                                },
                                borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                                child: Container(
                                  padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected 
                                          ? AppConstants.primaryColor 
                                          : Colors.grey[300]!,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                                    color: isSelected 
                                        ? AppConstants.primaryColor.withOpacity(0.1) 
                                        : Colors.transparent,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        icons[vehicleType] ?? '🚗',
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                      const SizedBox(width: AppConstants.mediumSpacing),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              vehicleType.toString().split('.').last.toUpperCase(),
                                              style: AppConstants.bodyStyle.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              descriptions[vehicleType] ?? '',
                                              style: AppConstants.captionStyle,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        _pricingService.formatCurrency(fare),
                                        style: AppConstants.bodyStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppConstants.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.largeSpacing),

                  // Book Ride Button
                  CustomButton(
                    text: 'Book Ride - ${_pricingService.formatCurrency(_fares[_selectedVehicleType] ?? 0.0)}',
                    onPressed: _bookRide,
                    isLoading: _isBooking,
                  ),
                ],
              ),
            ),
    );
  }
}
