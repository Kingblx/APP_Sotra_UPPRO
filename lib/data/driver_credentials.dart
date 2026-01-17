import '../models/driver.dart';

/// Identifiants des chauffeurs SOTRA
/// En production, cela devrait être géré par un backend sécurisé
class DriverCredentials {
  static const List<Map<String, String>> _credentials = [
    {
      'id': 'driver1',
      'email': 'kouassi.jean@sotra.ci',
      'password': 'sotra2024',
      'name': 'Kouassi Jean',
      'phone': '+225 07 12 34 56',
      'license': 'CI-DRV-001',
      'lineId': '201',
    },
    {
      'id': 'driver2',
      'email': 'kouame.marie@sotra.ci',
      'password': 'sotra2024',
      'name': 'Kouamé Marie',
      'phone': '+225 07 23 45 67',
      'license': 'CI-DRV-002',
      'lineId': '201',
    },
    {
      'id': 'driver3',
      'email': 'yao.paul@sotra.ci',
      'password': 'sotra2024',
      'name': 'Yao Paul',
      'phone': '+225 07 34 56 78',
      'license': 'CI-DRV-003',
      'lineId': '301',
    },
    {
      'id': 'driver4',
      'email': 'amani.sophie@sotra.ci',
      'password': 'sotra2024',
      'name': 'Amani Sophie',
      'phone': '+225 07 45 67 89',
      'license': 'CI-DRV-004',
      'lineId': '401',
    },
  ];

  /// Valide les identifiants d'un chauffeur
  /// Retourne le Driver si les identifiants sont corrects, null sinon
  static Driver? validateCredentials(String email, String password) {
    try {
      final cred = _credentials.firstWhere(
        (c) => c['email'] == email && c['password'] == password,
      );
      
      return Driver(
        id: cred['id']!,
        name: cred['name']!,
        email: cred['email']!,
        phone: cred['phone']!,
        licenseNumber: cred['license']!,
        busLineId: cred['lineId'],
        isActive: true,
      );
    } catch (e) {
      return null;
    }
  }

  /// Récupère un chauffeur par son ID
  static Driver? getDriverById(String id) {
    try {
      final cred = _credentials.firstWhere((c) => c['id'] == id);
      
      return Driver(
        id: cred['id']!,
        name: cred['name']!,
        email: cred['email']!,
        phone: cred['phone']!,
        licenseNumber: cred['license']!,
        busLineId: cred['lineId'],
        isActive: true,
      );
    } catch (e) {
      return null;
    }
  }

  /// Retourne tous les chauffeurs (pour debug/admin)
  static List<Driver> getAllDrivers() {
    return _credentials.map((cred) {
      return Driver(
        id: cred['id']!,
        name: cred['name']!,
        email: cred['email']!,
        phone: cred['phone']!,
        licenseNumber: cred['license']!,
        busLineId: cred['lineId'],
        isActive: true,
      );
    }).toList();
  }
}
