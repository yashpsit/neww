import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../user_credentials.dart';

class SessionManager {
  static const String keyUserId = 'user_id';
  static const String keyEmail = 'email';
  static const String keyRole = 'role';
  static const String keyInfraCode = 'infra_code';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyRentalDetails = 'rental_details';

  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String role,
    required String infraCode,
    Map<String, dynamic>? rentalDetails,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUserId, userId);
    await prefs.setString(keyEmail, email);
    await prefs.setString(keyRole, role);
    await prefs.setString(keyInfraCode, infraCode);
    await prefs.setBool(keyIsLoggedIn, true);
    
    // Save rental details if provided (for role 3 users)
    if (rentalDetails != null) {
      await prefs.setString(keyRentalDetails, json.encode(rentalDetails));
    }
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    return userId != null && userId.isNotEmpty;
  }

  static Future<void> loadUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    UserCredentials().user_id = prefs.getString(keyUserId);
    UserCredentials().email = prefs.getString(keyEmail);
    UserCredentials().role = prefs.getString(keyRole);
    UserCredentials().infra_code = prefs.getString(keyInfraCode);
    
    // Load rental details if available
    final rentalDetailsJson = prefs.getString(keyRentalDetails);
    if (rentalDetailsJson != null && rentalDetailsJson.isNotEmpty) {
      UserCredentials().rentalDetails = json.decode(rentalDetailsJson);
    }
    
  }
  
  static Future<Map<String, dynamic>?> getRentalDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final rentalDetailsJson = prefs.getString(keyRentalDetails);
    if (rentalDetailsJson != null && rentalDetailsJson.isNotEmpty) {
      return json.decode(rentalDetailsJson);
    }
    return null;
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
