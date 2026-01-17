import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/ticket.dart';
import '../models/user.dart';
import '../models/notification.dart';
import '../models/bus.dart';

class MockData {
  static const Color sotraGreen = Color(0xFF009E60);

  static List<BusStop> getBusStops() {
    return const [
      BusStop(
        id: '1',
        name: 'INP-HB',
        lat: 6.8206,
        lng: -5.2767,
      ),
      BusStop(
        id: '2',
        name: 'Marché de Yamoussoukro',
        lat: 6.8195,
        lng: -5.274,
      ),
      BusStop(
        id: '3',
        name: 'Quartier 220 Logements',
        lat: 6.825,
        lng: -5.28,
      ),
      BusStop(
        id: '4',
        name: 'Basilique Notre-Dame de la Paix',
        lat: 6.8088,
        lng: -5.2666,
      ),
      BusStop(
        id: '5',
        name: 'Gare routière',
        lat: 6.823,
        lng: -5.27,
      ),
    ];
  }

  static List<BusLine> getBusLines() {
    final stops = getBusStops();
    return [
      BusLine(
        id: '201',
        name: 'Ligne 201',
        route: 'INP-HB → Marché',
        color: sotraGreen,
        stops: stops.sublist(0, 3),
        frequency: '15 min',
      ),
      BusLine(
        id: '301',
        name: 'Ligne 301',
        route: 'Gare routière → Basilique',
        color: Colors.orange.shade600,
        stops: stops.sublist(2, 5),
        frequency: '20 min',
      ),
      BusLine(
        id: '401',
        name: 'Ligne 401',
        route: 'INP-HB → Basilique',
        color: Colors.blue.shade600,
        stops: stops,
        frequency: '25 min',
      ),
    ];
  }

  static List<Ticket> getTransactions() {
    return [
      Ticket(
        id: 'tx1',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        description: 'Trajet Ligne 201 - INP-HB → Marché',
        amount: -200.0,
      ),
      Ticket(
        id: 'tx2',
        date: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Rechargement carte',
        amount: 5000.0,
      ),
      Ticket(
        id: 'tx3',
        date: DateTime.now().subtract(const Duration(days: 2)),
        description: 'Trajet Ligne 301 - Gare routière → Basilique',
        amount: -250.0,
      ),
    ];
  }

  static AppUser getUser() {
    return const AppUser(
      id: 'user1',
      name: 'Jean Dupont',
      email: 'jean.dupont@example.com',
      phone: '+225 01 23 45 67',
      balance: 3200.0,
    );
  }

  static LatLng getYamoussoukroCenter() {
    return const LatLng(6.8206, -5.2767);
  }

  /// Retourne la liste des bus avec leurs positions GPS simulées
  /// 
  /// Ces positions représentent celles des téléphones des chauffeurs.
  /// Dans un vrai backend, ces données viendraient d'une API REST ou Firebase.
  static List<Bus> getBuses() {
    final now = DateTime.now();
    return [
      Bus(
        id: 'bus_201_1',
        lineId: '201',
        driverName: 'Kouassi Jean',
        latitude: 6.8210,
        longitude: -5.2765,
        lastUpdate: now.subtract(const Duration(minutes: 2)),
        passengerCount: 15,
      ),
      Bus(
        id: 'bus_201_2',
        lineId: '201',
        driverName: 'Kouamé Marie',
        latitude: 6.8190,
        longitude: -5.2745,
        lastUpdate: now.subtract(const Duration(minutes: 5)),
        passengerCount: 22,
      ),
      Bus(
        id: 'bus_301_1',
        lineId: '301',
        driverName: 'Yao Paul',
        latitude: 6.8230,
        longitude: -5.2700,
        lastUpdate: now.subtract(const Duration(minutes: 1)),
        passengerCount: 8,
      ),
      Bus(
        id: 'bus_401_1',
        lineId: '401',
        driverName: 'Amani Sophie',
        latitude: 6.8085,
        longitude: -5.2668,
        lastUpdate: now.subtract(const Duration(minutes: 3)),
        passengerCount: 18,
      ),
    ];
  }

  static List<AppNotification> getNotifications() {
    return [
      AppNotification(
        id: 'notif1',
        title: 'Bus en approche',
        message: 'Le bus de la ligne 201 arrive dans 5 minutes à l\'arrêt INP-HB',
        date: DateTime.now().subtract(const Duration(minutes: 10)),
        isRead: false,
        type: NotificationType.bus,
      ),
      AppNotification(
        id: 'notif2',
        title: 'Trajet validé',
        message: 'Votre trajet sur la ligne 301 a été validé avec succès',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: false,
        type: NotificationType.success,
      ),
      AppNotification(
        id: 'notif3',
        title: 'Solde faible',
        message: 'Votre solde est inférieur à 1000 FCFA. Pensez à recharger votre carte',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        isRead: true,
        type: NotificationType.warning,
      ),
      AppNotification(
        id: 'notif4',
        title: 'Nouvelle ligne disponible',
        message: 'La ligne 401 est maintenant disponible pour vos trajets',
        date: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
        type: NotificationType.info,
      ),
      AppNotification(
        id: 'notif5',
        title: 'Ticket acheté',
        message: 'Vous avez acheté un ticket pour la ligne 201. Montant: 200 FCFA',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        isRead: true,
        type: NotificationType.ticket,
      ),
      AppNotification(
        id: 'notif6',
        title: 'Maintenance programmée',
        message: 'Une maintenance est prévue le 15/12/2024 de 22h à 6h. Les services seront interrompus',
        date: DateTime.now().subtract(const Duration(days: 2)),
        isRead: true,
        type: NotificationType.warning,
      ),
    ];
  }
}


