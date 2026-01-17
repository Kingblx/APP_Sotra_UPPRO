# Plan d'Intégration Backend (Laravel + PostgreSQL) pour SOTRA

Ce document détaille l'architecture et les étapes nécessaires pour migrer l'application SOTRA d'une structure de données simulées (Mock) vers un backend robuste utilisant Laravel et PostgreSQL.

## 1. Architecture de la Base de Données (PostgreSQL)

Nous allons structurer la base de données pour refléter les modèles Dart existants tout en ajoutant les contraintes relationnelles nécessaires.

### Tables Principales

#### `users` (Table unifiée ou séparée pour Passagers et Chauffeurs)
Pour simplifier l'authentification (Laravel Sanctum), nous utiliserons une table `users` standard avec un champ `role` ou `type`.

```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'passenger', -- 'passenger', 'driver', 'admin'
    balance DECIMAL(10, 2) DEFAULT 0.00,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);
```

#### `driver_profiles` (Informations spécifiques aux chauffeurs)
Pour stocker les données spécifiques aux chauffeurs (`Driver` model) sans polluer la table `users`.

```sql
CREATE TABLE driver_profiles (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    license_number VARCHAR(50) NOT NULL,
    assigned_line_id VARCHAR(50), -- Peut être null si non assigné
    is_active BOOLEAN DEFAULT TRUE
);
```

#### `bus_lines`
Correspond au modèle `BusLine`.

```sql
CREATE TABLE bus_lines (
    id VARCHAR(50) PRIMARY KEY, -- ex: "201", "301"
    name VARCHAR(100) NOT NULL,
    route_description TEXT,
    color_hex VARCHAR(10), -- ex: "#FF0000"
    frequency VARCHAR(50)
);
```

#### `bus_stops`
Correspond au modèle `BusStop`.

```sql
CREATE TABLE bus_stops (
    id VARCHAR(50) PRIMARY KEY,
    line_id VARCHAR(50) REFERENCES bus_lines(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(10, 8) NOT NULL,
    sequence_order INT NOT NULL -- Ordre de l'arrêt sur la ligne
);
```

#### `buses` (Position en temps réel)
Correspond au modèle `Bus`. Cette table sera mise à jour fréquemment par l'application chauffeur.

```sql
CREATE TABLE buses (
    id VARCHAR(50) PRIMARY KEY,
    line_id VARCHAR(50) REFERENCES bus_lines(id),
    driver_id BIGINT REFERENCES users(id), -- Le chauffeur actuel
    latitude DECIMAL(10, 8),
    longitude DECIMAL(10, 8),
    passenger_count INT DEFAULT 0,
    last_update TIMESTAMP
);
```

#### `tickets`
Correspond au modèle `Ticket`.

```sql
CREATE TABLE tickets (
    id UUID PRIMARY KEY, -- UUID pour éviter la prédiction des IDs
    user_id BIGINT REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'valid', -- 'valid', 'used', 'expired', 'pending'
    amount DECIMAL(8, 2) NOT NULL,
    description VARCHAR(255),
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    validated_at TIMESTAMP,
    validated_by_driver_id BIGINT REFERENCES users(id) -- Chauffeur qui a scanné
);
```

#### `notifications`
Correspond au modèle `AppNotification`.

```sql
CREATE TABLE notifications (
    id UUID PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(100),
    message TEXT,
    type VARCHAR(20), -- 'info', 'success', 'warning', etc.
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## 2. Architecture Laravel (Backend)

### Structure des Dossiers Suggérée

*   **Models**: `User`, `DriverProfile`, `BusLine`, `BusStop`, `Bus`, `Ticket`, `Notification`
*   **Controllers**:
    *   `AuthController`: Login, Register, Logout, User Profile.
    *   `BusNetworkController`: Récupération des lignes, arrêts et positions des bus.
    *   `TicketController`: Achat, Liste des tickets, Validation (scan QR).
    *   `DriverController`: Mise à jour position bus, Toggle disponibilité.

### Services & Logique
1.  **Authentification**: Utiliser **Laravel Sanctum** pour l'authentification par token (Bearer Token) simple et efficace pour les mobiles.
2.  **Gestion des Rôles**: Un Middleware `CheckRole` pour sécuriser les routes (ex: seul un chauffeur peut appeler `/tickets/validate`).

---

## 3. API Endpoints

Voici les endpoints clés que votre application Flutter devra consommer.

### Authentification (`/api/auth`)
*   `POST /login`
    *   Body: `{ "email": "...", "password": "..." }`
    *   Response: `{ "token": "...", "user": { ... } }`
*   `POST /register`
    *   Body: `{ "name": "...", "email": "...", "password": "...", "phone": "..." }`
*   `POST /logout` (Auth Req)

### Données Réseau (`/api/network`)
*   `GET /lines` : Liste de toutes les lignes.
*   `GET /lines/{id}/stops` : Arrêts d'une ligne spécifique.
*   `GET /buses` : Positions en temps réel de tous les bus actifs (à poller régulièrement).

### Tickets (`/api/tickets`)
*   `GET /my-tickets` : Historique des tickets de l'utilisateur.
*   `POST /purchase` : Acheter un ticket (débite le solde).
*   `POST /validate` (Chauffeur uniquement) :
    *   Body: `{ "ticket_id": "UUID..." }`
    *   Action: Marque le ticket comme 'used'.

### Chauffeur (`/api/driver`)
*   `POST /update-position`
    *   Body: `{ "latitude": ..., "longitude": ..., "line_id": ... }`
*   `POST /toggle-status` : Activer/Désactiver le service.

---

## 4. Stratégie d'Intégration Flutter

### Étape 1 : Configuration HTTP
Ajouter le package `dio` (recommandé pour sa gestion des intercepteurs) ou `http`.

```yaml
dependencies:
  dio: ^5.0.0
  flutter_secure_storage: ^9.0.0 # Pour stocker le token de manière sécurisée
```

### Étape 2 : Création du Service API (`ApiService`)
Créer une classe singleton qui gère toutes les requêtes HTTP et injecte automatiquement le token d'authentification.

```dart
class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://<VOTRE_IP_LOCALE>:8000/api'));

  // Méthodes: login, getLines, purchaseTicket, etc.
}
```

### Étape 3 : Remplacement des Mocks
1.  **AuthService** : Remplacer `SharedPreferences` (partie logique métier) par des appels à `ApiService.login()`. Garder `SharedPreferences` ou `SecureStorage` uniquement pour persister le Token.
2.  **DirectionsService / LocationService** : Au lieu de générer des points aléatoires, appeler `ApiService.getBuses()` pour récupérer les vraies positions.
3.  **TicketsScreen** : Charger la liste depuis l'API.

### Étape 4 : Tests
1.  Lancer le serveur Laravel (`php artisan serve --host 0.0.0.0`).
2.  Connecter le téléphone/émulateur au même réseau Wi-Fi.
3.  Tester les flux d'inscription, d'achat et de validation.
