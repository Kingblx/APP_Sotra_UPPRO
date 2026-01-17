# Configuration Google Maps pour SOTRA YAM-Connect

## 📋 Prérequis

Pour utiliser Google Maps dans l'application Flutter, vous devez :

1. **Créer un projet sur Google Cloud Console**
   - Aller sur [Google Cloud Console](https://console.cloud.google.com/)
   - Créer un nouveau projet ou utiliser un projet existant
   - Activer l'API **Maps SDK for Android** et **Maps SDK for iOS**

2. **Obtenir une clé API**
   - Dans Google Cloud Console, aller dans "APIs & Services" > "Credentials"
   - Créer une nouvelle clé API
   - **Important** : Restreindre la clé API pour la sécurité (par package name)

## 🔧 Configuration Android

### 1. Ajouter la clé API dans `android/app/src/main/AndroidManifest.xml`

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application>
        <!-- Votre clé API Google Maps -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="VOTRE_CLE_API_ANDROID"/>
    </application>
</manifest>
```

### 2. Vérifier les permissions dans `AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

## 🍎 Configuration iOS

### 1. Ajouter la clé API dans `ios/Runner/AppDelegate.swift`

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("VOTRE_CLE_API_IOS")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 2. Ajouter les permissions dans `ios/Runner/Info.plist`

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application a besoin de votre position pour afficher les bus à proximité</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>Cette application a besoin de votre position pour afficher les bus à proximité</string>
```

## 📦 Installation des dépendances

Les dépendances sont déjà ajoutées dans `pubspec.yaml` :

```yaml
dependencies:
  google_maps_flutter: ^2.9.0
  geolocator: ^13.0.1
```

Exécuter :
```bash
flutter pub get
```

## 🏗️ Architecture du code

### Structure des fichiers

```
lib/
├── models/
│   └── bus.dart              # Modèle Bus avec position GPS
├── services/
│   └── location_service.dart # Service de géolocalisation
├── widgets/
│   └── google_map_widget.dart # Widget Google Maps personnalisé
└── data/
    └── mock_data.dart        # Données mockées (bus, arrêts)
```

### Fonctionnement

1. **LocationService** (`lib/services/location_service.dart`)
   - Gère les permissions GPS
   - Récupère la position actuelle de l'utilisateur
   - Peut écouter les changements de position en temps réel

2. **GoogleMapWidget** (`lib/widgets/google_map_widget.dart`)
   - Widget réutilisable pour afficher Google Maps
   - Affiche :
     - Position GPS de l'utilisateur (marqueur bleu)
     - Positions des bus (marqueurs verts)
     - Arrêts de bus (marqueurs orange)
     - Polylines pour les trajets

3. **Modèle Bus** (`lib/models/bus.dart`)
   - Représente un bus avec sa position GPS
   - Méthodes `fromJson()` et `toJson()` pour intégration backend

4. **Données mockées** (`lib/data/mock_data.dart`)
   - `getBuses()` : Retourne des bus avec positions simulées
   - Prêt pour être remplacé par des appels API

## 🔌 Intégration backend (future)

### Pour Firebase Firestore

```dart
// Exemple de récupération depuis Firestore
Stream<List<Bus>> getBusesFromFirestore() {
  return FirebaseFirestore.instance
      .collection('buses')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => Bus.fromJson(doc.data()))
          .toList());
}
```

### Pour API REST

```dart
// Exemple d'appel API
Future<List<Bus>> getBusesFromAPI() async {
  final response = await http.get(Uri.parse('https://api.sotra.ci/buses'));
  final List<dynamic> data = json.decode(response.body);
  return data.map((json) => Bus.fromJson(json)).toList();
}
```

## 🚀 Utilisation

### Dans un écran

```dart
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../widgets/google_map_widget.dart';
import '../services/location_service.dart';

// Récupérer la position utilisateur
final position = await LocationService.getCurrentPosition();
final userLatLng = LatLng(position.latitude, position.longitude);

// Afficher la carte
GoogleMapWidget(
  center: userLatLng,
  userPosition: userLatLng,
  buses: MockData.getBuses(),
  busStops: MockData.getBusStops(),
)
```

## ⚠️ Notes importantes

- **Permissions** : L'application demande automatiquement les permissions GPS au premier lancement
- **Simulation** : Les positions des bus sont simulées pour l'instant
- **Performance** : Google Maps gère automatiquement le cache des tuiles
- **Sécurité** : Restreignez toujours vos clés API dans Google Cloud Console

## 📝 Prochaines étapes

1. Configurer les clés API Google Maps (Android et iOS)
2. Tester la récupération de la position GPS
3. Remplacer les données mockées par des appels backend
4. Implémenter la mise à jour en temps réel des positions des bus

