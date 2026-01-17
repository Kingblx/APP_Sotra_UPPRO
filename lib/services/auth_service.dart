import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../data/driver_credentials.dart';
import '../models/user.dart';
import '../models/driver.dart';

class AuthService {
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyUserType = 'user_type'; // 'passenger' ou 'driver'
  static const _keyName = 'user_name';
  static const _keyEmail = 'user_email';
  static const _keyPhone = 'user_phone';
  static const _keyBalance = 'user_balance';
  static const _keyDriverId = 'driver_id';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, value);
  }

  /// Retourne le type d'utilisateur connecté ('passenger' ou 'driver')
  static Future<String> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserType) ?? 'passenger';
  }

  /// Vérifie si l'utilisateur connecté est un chauffeur
  static Future<bool> isDriver() async {
    final type = await getUserType();
    return type == 'driver';
  }

  static Future<AppUser> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final mock = MockData.getUser();
    final name = prefs.getString(_keyName) ?? mock.name;
    final email = prefs.getString(_keyEmail) ?? mock.email;
    final phone = prefs.getString(_keyPhone) ?? mock.phone;
    final balance = prefs.getDouble(_keyBalance) ?? mock.balance;
    return AppUser(
      id: mock.id,
      name: name,
      email: email,
      phone: phone,
      balance: balance,
    );
  }

  /// Charge les données du chauffeur connecté
  static Future<Driver?> loadDriver() async {
    final prefs = await SharedPreferences.getInstance();
    final driverId = prefs.getString(_keyDriverId);
    if (driverId == null) return null;
    return DriverCredentials.getDriverById(driverId);
  }

  static Future<void> saveUser(AppUser user, {bool loggedIn = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, user.name);
    await prefs.setString(_keyEmail, user.email);
    await prefs.setString(_keyPhone, user.phone);
    await prefs.setDouble(_keyBalance, user.balance);
    await prefs.setBool(_keyLoggedIn, loggedIn);
    await prefs.setString(_keyUserType, 'passenger');
  }

  static Future<void> updateBalance(double newBalance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyBalance, newBalance);
  }

  /// Sauvegarde les données du chauffeur connecté
  static Future<void> saveDriver(Driver driver, {bool loggedIn = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDriverId, driver.id);
    await prefs.setString(_keyName, driver.name);
    await prefs.setString(_keyEmail, driver.email);
    await prefs.setString(_keyPhone, driver.phone);
    await prefs.setBool(_keyLoggedIn, loggedIn);
    await prefs.setString(_keyUserType, 'driver');
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyPhone);
    await prefs.remove(_keyBalance);
    await prefs.remove(_keyDriverId);
    await prefs.remove(_keyUserType);
    await prefs.setBool(_keyLoggedIn, false);
  }
}



