import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/ride.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../map/map_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  List<Ride> _recentRides = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecentRides();
  }

  Future<void> _loadRecentRides() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final rides = await _databaseService.getRidesByUserId(user.id!);
        setState(() {
          _recentRides = rides.take(3).toList(); // Show only last 3 rides
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading recent rides: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
        title: Text(
          'Hello, ${user?.firstName ?? 'User'}!',
          style: const TextStyle(
            color: AppConstants.onPrimaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: AppConstants.onPrimaryColor,
            ),
            onPressed: _signOut,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRecentRides,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.mediumSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick Actions Card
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
                        'Quick Actions',
                        style: AppConstants.subHeadingStyle,
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Book a Ride',
                              icon: Icons.directions_car,
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const MapScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.mediumSpacing),

              // Recent Rides Section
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Rides',
                            style: AppConstants.subHeadingStyle,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const HistoryScreen(),
                                ),
                              );
                            },
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : _recentRides.isEmpty
                              ? const Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.history,
                                        size: 48,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: AppConstants.smallSpacing),
                                      Text(
                                        AppStrings.noRidesFound,
                                        style: AppConstants.captionStyle,
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  children: _recentRides
                                      .map((ride) => _buildRideItem(ride))
                                      .toList(),
                                ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.mediumSpacing),

              // Navigation Cards
              Row(
                children: [
                  Expanded(
                    child: _buildNavigationCard(
                      title: 'Map',
                      icon: Icons.map,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MapScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppConstants.mediumSpacing),
                  Expanded(
                    child: _buildNavigationCard(
                      title: 'History',
                      icon: Icons.history,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const HistoryScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.mediumSpacing),

              Row(
                children: [
                  Expanded(
                    child: _buildNavigationCard(
                      title: 'Profile',
                      icon: Icons.person,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppConstants.mediumSpacing),
                  const Expanded(child: SizedBox()), // Empty space for symmetry
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRideItem(Ride ride) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.smallSpacing),
            decoration: BoxDecoration(
              color: AppConstants.statusColors[ride.statusString] ?? Colors.grey,
              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
            ),
            child: const Icon(
              Icons.directions_car,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppConstants.mediumSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ride.dropoffLocation.address ?? 'Unknown destination',
                  style: AppConstants.bodyStyle.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${ride.vehicleTypeString} • ${ride.statusString}',
                  style: AppConstants.captionStyle,
                ),
              ],
            ),
          ),
          Text(
            '\$${ride.estimatedFare.toStringAsFixed(2)}',
            style: AppConstants.bodyStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: AppConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.mediumSpacing),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                title,
                style: AppConstants.bodyStyle.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
