import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'RideApp';
  static const String appVersion = '1.0.0';

  // Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color onSecondaryColor = Color(0xFF000000);
  static const Color onErrorColor = Color(0xFFFFFFFF);
  static const Color onBackgroundColor = Color(0xFF000000);
  static const Color onSurfaceColor = Color(0xFF000000);

  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: onBackgroundColor,
  );

  static const TextStyle subHeadingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: onBackgroundColor,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: onBackgroundColor,
  );

  static const TextStyle captionStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colors.grey,
  );

  // Spacing
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;

  // Border Radius
  static const double smallRadius = 8.0;
  static const double mediumRadius = 12.0;
  static const double largeRadius = 16.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Map Settings
  static const double defaultZoom = 15.0;
  static const double defaultMapHeight = 300.0;

  // API Keys (Replace with your actual keys)
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // Default Locations (Example coordinates)
  static const double defaultLatitude = 37.7749;
  static const double defaultLongitude = -122.4194;

  // Vehicle Type Colors
  static const Map<String, Color> vehicleTypeColors = {
    'Economy': Color(0xFF4CAF50),
    'Comfort': Color(0xFF2196F3),
    'Premium': Color(0xFF9C27B0),
  };

  // Status Colors
  static const Map<String, Color> statusColors = {
    'Pending': Color(0xFFFF9800),
    'Accepted': Color(0xFF2196F3),
    'In Progress': Color(0xFF4CAF50),
    'Completed': Color(0xFF8BC34A),
    'Cancelled': Color(0xFFF44336),
  };
}

class AppStrings {
  // Authentication
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String signOut = 'Sign Out';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String firstName = 'First Name';
  static const String lastName = 'Last Name';
  static const String phoneNumber = 'Phone Number';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account?";
  static const String alreadyHaveAccount = 'Already have an account?';

  // Navigation
  static const String dashboard = 'Dashboard';
  static const String map = 'Map';
  static const String history = 'History';
  static const String profile = 'Profile';

  // Ride Booking
  static const String whereToGo = 'Where to go?';
  static const String pickupLocation = 'Pickup Location';
  static const String dropoffLocation = 'Drop-off Location';
  static const String bookRide = 'Book Ride';
  static const String selectVehicle = 'Select Vehicle Type';
  static const String estimatedFare = 'Estimated Fare';
  static const String estimatedTime = 'Estimated Time';
  static const String distance = 'Distance';

  // Vehicle Types
  static const String economy = 'Economy';
  static const String comfort = 'Comfort';
  static const String premium = 'Premium';

  // Status Messages
  static const String loading = 'Loading...';
  static const String noRidesFound = 'No rides found';
  static const String locationPermissionDenied = 'Location permission denied';
  static const String locationServiceDisabled = 'Location service disabled';
  static const String errorOccurred = 'An error occurred';
  static const String tryAgain = 'Try Again';

  // Success Messages
  static const String rideBooked = 'Ride booked successfully!';
  static const String signInSuccess = 'Signed in successfully!';
  static const String signUpSuccess = 'Account created successfully!';

  // Error Messages
  static const String invalidCredentials = 'Invalid email or password';
  static const String userAlreadyExists = 'User already exists';
  static const String weakPassword = 'Password is too weak';
  static const String invalidEmail = 'Invalid email address';
  static const String fieldsRequired = 'All fields are required';
}
