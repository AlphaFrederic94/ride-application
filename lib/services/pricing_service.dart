import '../models/ride.dart';
import 'database_service.dart';

class PricingService {
  static final PricingService _instance = PricingService._internal();
  factory PricingService() => _instance;
  PricingService._internal();

  final DatabaseService _databaseService = DatabaseService();

  Future<double> calculateFare({
    required VehicleType vehicleType,
    required double distance, // in kilometers
    required int duration, // in minutes
  }) async {
    final pricing = await _databaseService.getPricingForVehicleType(
      vehicleType.index,
    );

    final baseFare = pricing['baseFare'] ?? 5.0;
    final perKmRate = pricing['perKmRate'] ?? 1.5;
    final perMinuteRate = pricing['perMinuteRate'] ?? 0.25;

    double fare = baseFare + (distance * perKmRate) + (duration * perMinuteRate);

    // Apply surge pricing during peak hours (simplified)
    final now = DateTime.now();
    if (_isPeakHour(now)) {
      fare *= 1.5; // 50% surge
    }

    return double.parse(fare.toStringAsFixed(2));
  }

  bool _isPeakHour(DateTime dateTime) {
    final hour = dateTime.hour;
    // Peak hours: 7-9 AM and 5-7 PM
    return (hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19);
  }

  Map<VehicleType, String> getVehicleTypeDescriptions() {
    return {
      VehicleType.economy: 'Affordable rides for everyday trips',
      VehicleType.comfort: 'More space and comfort for your journey',
      VehicleType.premium: 'Top-tier vehicles with premium service',
    };
  }

  Map<VehicleType, String> getVehicleTypeIcons() {
    return {
      VehicleType.economy: '🚗',
      VehicleType.comfort: '🚙',
      VehicleType.premium: '🚘',
    };
  }

  Future<Map<VehicleType, double>> calculateAllFares({
    required double distance,
    required int duration,
  }) async {
    Map<VehicleType, double> fares = {};

    for (VehicleType vehicleType in VehicleType.values) {
      fares[vehicleType] = await calculateFare(
        vehicleType: vehicleType,
        distance: distance,
        duration: duration,
      );
    }

    return fares;
  }

  String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  double getEstimatedTime(double distance) {
    // Rough estimation: 30 km/h average speed in city
    return (distance / 30) * 60; // Convert to minutes
  }
}
