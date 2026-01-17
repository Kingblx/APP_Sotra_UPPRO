/// Modèle représentant un bus avec sa position GPS actuelle
/// 
/// Ce modèle est conçu pour être facilement connecté à un backend :
/// - Les données peuvent venir d'une API REST ou Firebase
/// - La position GPS représente celle du téléphone du chauffeur
class Bus {
  final String id;
  final String lineId; // ID de la ligne de bus (ex: "201", "301")
  final String driverName; // Nom du chauffeur (pour simulation)
  final double latitude;
  final double longitude;
  final DateTime lastUpdate; // Dernière mise à jour de la position
  final int? passengerCount; // Nombre de passagers (optionnel)

  const Bus({
    required this.id,
    required this.lineId,
    required this.driverName,
    required this.latitude,
    required this.longitude,
    required this.lastUpdate,
    this.passengerCount,
  });

  /// Crée un Bus depuis un JSON (pour intégration backend future)
  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'] as String,
      lineId: json['lineId'] as String,
      driverName: json['driverName'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      lastUpdate: DateTime.parse(json['lastUpdate'] as String),
      passengerCount: json['passengerCount'] as int?,
    );
  }

  /// Convertit un Bus en JSON (pour envoi au backend)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lineId': lineId,
      'driverName': driverName,
      'latitude': latitude,
      'longitude': longitude,
      'lastUpdate': lastUpdate.toIso8601String(),
      'passengerCount': passengerCount,
    };
  }

  /// Crée une copie avec des valeurs modifiées
  Bus copyWith({
    String? id,
    String? lineId,
    String? driverName,
    double? latitude,
    double? longitude,
    DateTime? lastUpdate,
    int? passengerCount,
  }) {
    return Bus(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      driverName: driverName ?? this.driverName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      passengerCount: passengerCount ?? this.passengerCount,
    );
  }
}

