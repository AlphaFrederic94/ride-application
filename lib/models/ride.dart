import 'location.dart';

enum RideStatus { pending, accepted, inProgress, completed, cancelled }

enum VehicleType { economy, comfort, premium }

class Ride {
  final int? id;
  final int userId;
  final Location pickupLocation;
  final Location dropoffLocation;
  final VehicleType vehicleType;
  final double estimatedFare;
  final double? actualFare;
  final double distance;
  final int estimatedDuration; // in minutes
  final RideStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  Ride({
    this.id,
    required this.userId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.vehicleType,
    required this.estimatedFare,
    this.actualFare,
    required this.distance,
    required this.estimatedDuration,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'pickupLatitude': pickupLocation.latitude,
      'pickupLongitude': pickupLocation.longitude,
      'pickupAddress': pickupLocation.address,
      'dropoffLatitude': dropoffLocation.latitude,
      'dropoffLongitude': dropoffLocation.longitude,
      'dropoffAddress': dropoffLocation.address,
      'vehicleType': vehicleType.index,
      'estimatedFare': estimatedFare,
      'actualFare': actualFare,
      'distance': distance,
      'estimatedDuration': estimatedDuration,
      'status': status.index,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Ride.fromMap(Map<String, dynamic> map) {
    return Ride(
      id: map['id'],
      userId: map['userId'],
      pickupLocation: Location(
        latitude: map['pickupLatitude'],
        longitude: map['pickupLongitude'],
        address: map['pickupAddress'],
      ),
      dropoffLocation: Location(
        latitude: map['dropoffLatitude'],
        longitude: map['dropoffLongitude'],
        address: map['dropoffAddress'],
      ),
      vehicleType: VehicleType.values[map['vehicleType']],
      estimatedFare: map['estimatedFare'],
      actualFare: map['actualFare'],
      distance: map['distance'],
      estimatedDuration: map['estimatedDuration'],
      status: RideStatus.values[map['status']],
      createdAt: DateTime.parse(map['createdAt']),
      completedAt: map['completedAt'] != null 
          ? DateTime.parse(map['completedAt']) 
          : null,
    );
  }

  String get vehicleTypeString {
    switch (vehicleType) {
      case VehicleType.economy:
        return 'Economy';
      case VehicleType.comfort:
        return 'Comfort';
      case VehicleType.premium:
        return 'Premium';
    }
  }

  String get statusString {
    switch (status) {
      case RideStatus.pending:
        return 'Pending';
      case RideStatus.accepted:
        return 'Accepted';
      case RideStatus.inProgress:
        return 'In Progress';
      case RideStatus.completed:
        return 'Completed';
      case RideStatus.cancelled:
        return 'Cancelled';
    }
  }
}
