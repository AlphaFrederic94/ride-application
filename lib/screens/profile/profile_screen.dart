import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/ride.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();
  
  int _totalRides = 0;
  double _totalSpent = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserStats();
  }

  Future<void> _loadUserStats() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final rides = await _databaseService.getRidesByUserId(user.id!);
        final completedRides = rides.where((ride) => 
          ride.status == RideStatus.completed).toList();
        
        double totalSpent = 0.0;
        for (final ride in completedRides) {
          totalSpent += ride.actualFare ?? ride.estimatedFare;
        }

        setState(() {
          _totalRides = completedRides.length;
          _totalSpent = totalSpent;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user stats: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _authService.signOut();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Sign Out',
                style: TextStyle(color: AppConstants.errorColor),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        title: const Text(
          'Profile',
          style: TextStyle(color: AppConstants.onPrimaryColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.onPrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.mediumSpacing),
              child: Column(
                children: [
                  // Profile Header Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.largeSpacing),
                      child: Column(
                        children: [
                          // Profile Avatar
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppConstants.primaryColor,
                            child: Text(
                              user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.onPrimaryColor,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          // User Name
                          Text(
                            user?.fullName ?? 'Unknown User',
                            style: AppConstants.headingStyle,
                            textAlign: TextAlign.center,
                          ),
                          
                          const SizedBox(height: AppConstants.smallSpacing),
                          
                          // User Email
                          Text(
                            user?.email ?? '',
                            style: AppConstants.captionStyle,
                            textAlign: TextAlign.center,
                          ),
                          
                          if (user?.phoneNumber != null) ...[
                            const SizedBox(height: AppConstants.smallSpacing),
                            Text(
                              user!.phoneNumber!,
                              style: AppConstants.captionStyle,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Statistics Card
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
                            'Your Statistics',
                            style: AppConstants.subHeadingStyle,
                          ),
                          
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.directions_car,
                                  title: 'Total Rides',
                                  value: _totalRides.toString(),
                                  color: AppConstants.primaryColor,
                                ),
                              ),
                              const SizedBox(width: AppConstants.mediumSpacing),
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.attach_money,
                                  title: 'Total Spent',
                                  value: '\$${_totalSpent.toStringAsFixed(2)}',
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Account Information Card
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
                            'Account Information',
                            style: AppConstants.subHeadingStyle,
                          ),
                          
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          _buildInfoRow('First Name', user?.firstName ?? ''),
                          _buildInfoRow('Last Name', user?.lastName ?? ''),
                          _buildInfoRow('Email', user?.email ?? ''),
                          if (user?.phoneNumber != null)
                            _buildInfoRow('Phone', user!.phoneNumber!),
                          _buildInfoRow(
                            'Member Since', 
                            user?.createdAt.toString().split(' ')[0] ?? '',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.largeSpacing),

                  // Sign Out Button
                  CustomButton(
                    text: AppStrings.signOut,
                    onPressed: _signOut,
                    backgroundColor: AppConstants.errorColor,
                    icon: Icons.logout,
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // App Version
                  Text(
                    'Version ${AppConstants.appVersion}',
                    style: AppConstants.captionStyle,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: color,
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            value,
            style: AppConstants.subHeadingStyle.copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppConstants.captionStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppConstants.captionStyle,
            ),
          ),
          const SizedBox(width: AppConstants.mediumSpacing),
          Expanded(
            child: Text(
              value,
              style: AppConstants.bodyStyle,
            ),
          ),
        ],
      ),
    );
  }
}
