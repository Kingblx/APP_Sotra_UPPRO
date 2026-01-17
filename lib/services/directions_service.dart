import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

/// Service pour récupérer un itinéraire routier via OSRM (Open Source Routing Machine)
///
/// - OSRM est gratuit et open-source, pas besoin de clé API
/// - Utilise le serveur public OSRM : router.project-osrm.org
/// - Prévu pour être branché sur un backend plus tard (ou serveur OSRM privé)
class DirectionsService {
  /// URL du serveur OSRM public
  ///
  /// Pour la production, vous pouvez utiliser votre propre serveur OSRM
  /// Note: Le serveur public utilise HTTP. Pour Android 9+, vous devrez peut-être
  /// configurer network_security_config.xml pour autoriser le trafic HTTP vers ce domaine.
  static const String osrmBaseUrl = 'http://router.project-osrm.org';

  /// Récupère une polyline routière entre plusieurs points (origine -> étapes -> destination)
  ///
  /// [points] : liste de points (au moins 2), le premier est l'origine, le dernier la destination.
  /// Retourne la liste des LatLng représentant la polyline routière qui suit les routes réelles.
  /// Si échec, retourne une liste vide.
  static Future<List<LatLng>> getRoute(List<LatLng> points) async {
    if (points.length < 2) return [];

    // OSRM utilise le format : longitude,latitude (inversé par rapport à Google)
    final coordinates = points.map((p) => '${p.longitude},${p.latitude}').join(';');

    // URL OSRM : /route/v1/{profile}/{coordinates}?overview=full&geometries=polyline
    // profile peut être : driving, walking, cycling
    final url =
        '$osrmBaseUrl/route/v1/driving/$coordinates?overview=full&geometries=polyline';

    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode != 200) {
        print('OSRM Error: Status ${response.statusCode}');
        return [];
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      
      // Vérifier le code de statut OSRM
      final code = data['code'] as String?;
      if (code != 'Ok') {
        print('OSRM Error: Code $code');
        return [];
      }

      final routes = data['routes'] as List?;
      if (routes == null || routes.isEmpty) {
        return [];
      }

      final route = routes[0] as Map<String, dynamic>;
      final geometry = route['geometry'] as String?;
      
      if (geometry == null || geometry.isEmpty) {
        return [];
      }

      // Décoder la polyline OSRM (même format que Google)
      return decodePolyline(geometry);
    } catch (e) {
      print('OSRM Exception: $e');
      return [];
    }
  }

  /// Décode une polyline encodée en liste de LatLng
  ///
  /// Implémente l’algorithme de décodage Google.
  static List<LatLng> decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}


