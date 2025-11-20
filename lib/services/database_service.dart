import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/ride.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'ride_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        phoneNumber TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Create rides table
    await db.execute('''
      CREATE TABLE rides(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        pickupLatitude REAL NOT NULL,
        pickupLongitude REAL NOT NULL,
        pickupAddress TEXT,
        dropoffLatitude REAL NOT NULL,
        dropoffLongitude REAL NOT NULL,
        dropoffAddress TEXT,
        vehicleType INTEGER NOT NULL,
        estimatedFare REAL NOT NULL,
        actualFare REAL,
        distance REAL NOT NULL,
        estimatedDuration INTEGER NOT NULL,
        status INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        completedAt TEXT,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Create pricing table
    await db.execute('''
      CREATE TABLE pricing(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleType INTEGER NOT NULL,
        baseFare REAL NOT NULL,
        perKmRate REAL NOT NULL,
        perMinuteRate REAL NOT NULL
      )
    ''');

    // Insert default pricing
    await db.insert('pricing', {
      'vehicleType': 0, // Economy
      'baseFare': 5.0,
      'perKmRate': 1.5,
      'perMinuteRate': 0.25,
    });

    await db.insert('pricing', {
      'vehicleType': 1, // Comfort
      'baseFare': 8.0,
      'perKmRate': 2.0,
      'perMinuteRate': 0.35,
    });

    await db.insert('pricing', {
      'vehicleType': 2, // Premium
      'baseFare': 12.0,
      'perKmRate': 3.0,
      'perMinuteRate': 0.50,
    });
  }

  // User operations
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // Ride operations
  Future<int> insertRide(Ride ride) async {
    final db = await database;
    return await db.insert('rides', ride.toMap());
  }

  Future<List<Ride>> getRidesByUserId(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'rides',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Ride.fromMap(maps[i]);
    });
  }

  Future<void> updateRideStatus(int rideId, RideStatus status) async {
    final db = await database;
    await db.update(
      'rides',
      {'status': status.index},
      where: 'id = ?',
      whereArgs: [rideId],
    );
  }

  // Pricing operations
  Future<Map<String, double>> getPricingForVehicleType(int vehicleType) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pricing',
      where: 'vehicleType = ?',
      whereArgs: [vehicleType],
    );

    if (maps.isNotEmpty) {
      return {
        'baseFare': maps.first['baseFare'],
        'perKmRate': maps.first['perKmRate'],
        'perMinuteRate': maps.first['perMinuteRate'],
      };
    }
    return {'baseFare': 5.0, 'perKmRate': 1.5, 'perMinuteRate': 0.25};
  }
}
