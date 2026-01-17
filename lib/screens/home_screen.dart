import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../data/mock_data.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/google_map_widget.dart';
import '../services/location_service.dart';
import 'itinerary_screen.dart';
import 'schedules_screen.dart';
import 'tickets_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  LatLng? _userPosition;
  GoogleMapController? _mapController;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  /// Charge la position GPS de l'utilisateur
  Future<void> _loadUserLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (mounted) {
      setState(() {
        _userPosition = position != null
            ? LatLng(position.latitude, position.longitude)
            : null;
        _isLoadingLocation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Utiliser toujours Yamoussoukro comme centre par défaut pour voir les marqueurs
    final center = MockData.getYamoussoukroCenter();
    final stops = MockData.getBusStops();
    final buses = MockData.getBuses();

    final PreferredSizeWidget appBar;
    final Widget body;

    if (_currentIndex == 0) {
      appBar = const CustomHomeAppBar();
      body = Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _isLoadingLocation
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      GoogleMapWidget(
                        center: center,
                        userPosition: _userPosition,
                        buses: buses,
                        busStops: stops,
                        initialZoom: 13.0, // Zoom plus proche pour voir les marqueurs
                        onMapCreated: (controller) {
                          _mapController = controller;
                          // Attendre un peu puis recentrer pour voir tous les marqueurs
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (_mapController != null && mounted) {
                              _mapController!.animateCamera(
                                CameraUpdate.newLatLngZoom(center, 13.0),
                              );
                            }
                          });
                        },
                      ),
                    ],
                  ),
          ),
          Positioned(
            right: 75,
            bottom: 30,
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ItineraryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.alt_route_rounded),
              label: const Text('Itinéraire'),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          // Bouton pour recentrer sur la position utilisateur
          if (_userPosition != null)
            Positioned(
              right: 24,
              top: 80,
              child: FloatingActionButton(
                onPressed: () {
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(_userPosition!, 15),
                  );
                },
                mini: true,
                child: const Icon(Icons.my_location_rounded),
              ),
            ),
        ],
      );
    } else if (_currentIndex == 1) {
      appBar = AppBar(
        title: const Text('Horaires'),
      );
      body = const SchedulesScreen();
    } else {
      appBar = AppBar(
        title: const Text('Mes tickets'),
      );
      body = const TicketsScreen();
    }

    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: YamBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

