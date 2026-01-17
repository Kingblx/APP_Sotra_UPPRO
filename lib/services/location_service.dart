import 'package:geolocator/geolocator.dart';

/// Service de gestion de la localisation GPS
/// 
/// Ce service encapsule la logique de récupération de la position GPS
/// et peut être facilement étendu pour envoyer la position au backend.
class LocationService {
  /// Vérifie et demande les permissions de localisation
  /// 
  /// Retourne true si les permissions sont accordées, false sinon
  static Future<bool> checkAndRequestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Le service de localisation n'est pas activé
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Les permissions sont définitivement refusées
      return false;
    }

    return true;
  }

  /// Récupère la position GPS actuelle de l'utilisateur
  /// 
  /// Retourne la position ou null en cas d'erreur
  static Future<Position?> getCurrentPosition() async {
    try {
      bool hasPermission = await checkAndRequestPermissions();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      // En cas d'erreur, retourner null
      // Dans un vrai backend, on pourrait logger l'erreur
      return null;
    }
  }

  /// Écoute les changements de position en temps réel
  /// 
  /// Utile pour suivre le déplacement de l'utilisateur
  /// et envoyer les mises à jour au backend
  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Mettre à jour toutes les 10 mètres
      ),
    );
  }

  /// Calcule la distance entre deux points GPS (en mètres)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}

