import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ride.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../utils/constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();
  
  List<Ride> _rides = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRides();
  }

  Future<void> _loadRides() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final rides = await _databaseService.getRidesByUserId(user.id!);
        setState(() {
          _rides = rides;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading rides: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        title: const Text(
          'Ride History',
          style: TextStyle(color: AppConstants.onPrimaryColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.onPrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rides.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: AppConstants.mediumSpacing),
                      Text(
                        AppStrings.noRidesFound,
                        style: AppConstants.subHeadingStyle,
                      ),
                      SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        'Your ride history will appear here',
                        style: AppConstants.captionStyle,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRides,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                    itemCount: _rides.length,
                    itemBuilder: (context, index) {
                      final ride = _rides[index];
                      return _buildRideCard(ride);
                    },
                  ),
                ),
    );
  }

  Widget _buildRideCard(Ride ride) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    final statusColor = AppConstants.statusColors[ride.statusString] ?? Colors.grey;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: AppConstants.mediumSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status and date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallSpacing,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                  ),
                  child: Text(
                    ride.statusString,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  dateFormat.format(ride.createdAt),
                  style: AppConstants.captionStyle,
                ),
              ],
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
                        ride.pickupLocation.address ?? 'Unknown location',
                        style: AppConstants.bodyStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.smallSpacing),

            // Connecting line
            Container(
              margin: const EdgeInsets.only(left: 6),
              width: 2,
              height: 20,
              color: Colors.grey[300],
            ),

            const SizedBox(height: AppConstants.smallSpacing),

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
                        ride.dropoffLocation.address ?? 'Unknown location',
                        style: AppConstants.bodyStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.mediumSpacing),

            // Trip details
            Container(
              padding: const EdgeInsets.all(AppConstants.smallSpacing),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(AppConstants.smallRadius),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vehicle',
                          style: AppConstants.captionStyle,
                        ),
                        Text(
                          ride.vehicleTypeString,
                          style: AppConstants.bodyStyle.copyWith(
                            fontWeight: FontWeight.w500,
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
                          'Distance',
                          style: AppConstants.captionStyle,
                        ),
                        Text(
                          '${ride.distance.toStringAsFixed(1)} km',
                          style: AppConstants.bodyStyle.copyWith(
                            fontWeight: FontWeight.w500,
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
                          'Duration',
                          style: AppConstants.captionStyle,
                        ),
                        Text(
                          '${ride.estimatedDuration} min',
                          style: AppConstants.bodyStyle.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Fare',
                        style: AppConstants.captionStyle,
                      ),
                      Text(
                        '\$${(ride.actualFare ?? ride.estimatedFare).toStringAsFixed(2)}',
                        style: AppConstants.bodyStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
