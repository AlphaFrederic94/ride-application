import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseService _databaseService = DatabaseService();
  static const String _userIdKey = 'user_id';
  static const String _isLoggedInKey = 'is_logged_in';

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<bool> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    try {
      // Check if user already exists
      final existingUser = await _databaseService.getUserByEmail(email);
      if (existingUser != null) {
        return false; // User already exists
      }

      // Create new user
      final user = User(
        email: email.toLowerCase().trim(),
        password: _hashPassword(password),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        phoneNumber: phoneNumber?.trim(),
        createdAt: DateTime.now(),
      );

      final userId = await _databaseService.insertUser(user);
      
      if (userId > 0) {
        _currentUser = user.copyWith(id: userId);
        await _saveUserSession(userId);
        return true;
      }
    } catch (e) {
      print('Error during sign up: $e');
    }
    return false;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _databaseService.getUserByEmail(email.toLowerCase().trim());
      
      if (user != null && _verifyPassword(password, user.password)) {
        _currentUser = user;
        await _saveUserSession(user.id!);
        return true;
      }
    } catch (e) {
      print('Error during sign in: $e');
    }
    return false;
  }

  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<bool> loadUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(_userIdKey);
      
      if (userId != null) {
        final user = await _databaseService.getUserById(userId);
        if (user != null) {
          _currentUser = user;
          return true;
        }
      }
    } catch (e) {
      print('Error loading user session: $e');
    }
    return false;
  }

  Future<void> _saveUserSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
    await prefs.setBool(_isLoggedInKey, true);
  }

  String _hashPassword(String password) {
    // In a real app, use a proper hashing algorithm like bcrypt
    // This is a simple implementation for demo purposes
    return password; // TODO: Implement proper password hashing
  }

  bool _verifyPassword(String password, String hashedPassword) {
    // In a real app, use proper password verification
    return password == hashedPassword; // TODO: Implement proper password verification
  }

  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool isValidPassword(String password) {
    // At least 6 characters
    return password.length >= 6;
  }

  String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }
    if (!isValidEmail(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (!isValidPassword(password)) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'This field is required';
    }
    if (name.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }
}
