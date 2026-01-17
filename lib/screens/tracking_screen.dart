import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/bus_line.dart';
import '../models/bus.dart';
import '../widgets/google_map_widget.dart';
import '../data/mock_data.dart';
import '../services/directions_service.dart';

class TrackingScreen extends StatefulWidget {
  final BusLine line;

  const TrackingScreen({super.key, required this.line});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late List<LatLng> _points;
  List<LatLng> _routePoints = [];
  bool _loadingRoute = true;
  Timer? _timer;
  int _currentIndex = 0;
  double _progress = 0.0;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _points = widget.line.stops
        .map((s) => LatLng(s.lat, s.lng))
        .toList(growable: false);
    
    // Charger la route via OSRM
    _fetchRoute();
  }

  Future<void> _fetchRoute() async {
    final route = await DirectionsService.getRoute(_points);
    if (!mounted) return;
    setState(() {
      _routePoints = route.isNotEmpty ? route : _points;
      _loadingRoute = false;
      
      // Démarrer le timer seulement après avoir chargé la route
      if (_routePoints.length > 1) {
        _startAnimation();
      }
    });
  }

  void _startAnimation() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        final maxIndex = _routePoints.length - 1;
        _currentIndex = (_currentIndex + 1) % _routePoints.length;
        _progress = maxIndex > 0 ? _currentIndex / maxIndex : 0.0;
      });
      // Animer la caméra pour suivre le bus
      if (_mapController != null && _routePoints.isNotEmpty) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(_routePoints[_currentIndex], 15),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayPoints = _routePoints.isNotEmpty ? _routePoints : _points;
    final center = displayPoints.isNotEmpty 
        ? displayPoints[_currentIndex.clamp(0, displayPoints.length - 1)] 
        : const LatLng(6.8206, -5.2767);

    final polyline = Polyline(
      polylineId: const PolylineId('route'),
      points: displayPoints,
      color: widget.line.color,
      width: 4,
    );

    // Simuler un bus à la position actuelle
    final simulatedBus = MockData.getBuses().firstWhere(
      (b) => b.lineId == widget.line.id,
      orElse: () => MockData.getBuses().first,
    );

    final String etaText = 'Arrive dans ${_etaInMinutes()} min';
    final String distanceText =
        'Distance estimée : ${(1 - _progress) * 4.5 + 0.5} km';

    return Scaffold(
      appBar: AppBar(
        title: Text('Suivi – Ligne ${widget.line.id}'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _loadingRoute
                ? const Center(child: CircularProgressIndicator())
                : GoogleMapWidget(
                    center: center,
                    buses: [
                      Bus(
                        id: simulatedBus.id,
                        lineId: simulatedBus.lineId,
                        driverName: simulatedBus.driverName,
                        latitude: center.latitude,
                        longitude: center.longitude,
                        lastUpdate: DateTime.now(),
                      ),
                    ],
                    busStops: widget.line.stops,
                    polylines: [polyline],
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                  ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
            child: _buildBottomInfoCard(context, etaText, distanceText),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfoCard(
    BuildContext context,
    String etaText,
    String distanceText,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bus #${widget.line.id}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              etaText,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _progress.clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place_rounded, size: 18),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    distanceText,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _etaInMinutes() {
    // Simulation simple : de 3 à 10 minutes selon la progression.
    final remainingRatio = 1 - _progress;
    return (3 + remainingRatio * 7).round();
  }
}


