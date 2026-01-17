import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../data/mock_data.dart';
import '../models/bus_line.dart';
import '../widgets/google_map_widget.dart';
import '../services/directions_service.dart';
import 'line_details_screen.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  late List<BusLine> _lines;
  late BusLine _selectedLine;
  final TextEditingController _fromController =
      TextEditingController(text: 'Ma position (GPS simulé)');
  final TextEditingController _toController = TextEditingController();
  List<LatLng> _routePoints = [];
  bool _loadingRoute = false;

  @override
  void initState() {
    super.initState();
    _lines = MockData.getBusLines();
    _selectedLine = _lines.first;
    _toController.text = _selectedLine.route.split('→').last.trim();
    _fetchRoute();
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  List<LatLng> get _polylinePoints => _selectedLine.stops
      .map((s) => LatLng(s.lat, s.lng))
      .toList(growable: false);

  Future<void> _fetchRoute() async {
    setState(() {
      _loadingRoute = true;
    });
    final points = await DirectionsService.getRoute(_polylinePoints);
    if (!mounted) return;
    setState(() {
      _routePoints = points.isNotEmpty ? points : _polylinePoints;
      _loadingRoute = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final center = MockData.getYamoussoukroCenter();
    final polyline = Polyline(
      polylineId: const PolylineId('route'),
      points: _routePoints.isNotEmpty ? _routePoints : _polylinePoints,
      color: Theme.of(context).colorScheme.primary,
      width: 4,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Itinéraire'),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _fromController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.my_location_rounded),
                        labelText: 'Départ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _toController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.place_rounded),
                        labelText: 'Arrivée',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Stack(
                    children: [
                      GoogleMapWidget(
                        center: center,
                        busStops: _selectedLine.stops,
                        polylines: [polyline],
                      ),
                      if (_loadingRoute)
                        Container(
                          color: Colors.white.withOpacity(0.6),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
            child: _buildBottomCard(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCard(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'line-chip-${_selectedLine.id}',
                  child: Chip(
                    label: Text('Ligne ${_selectedLine.id}'),
                    backgroundColor:
                        _selectedLine.color.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: _selectedLine.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<BusLine>(
                  icon: const Icon(Icons.swap_horiz_rounded),
                  onSelected: (line) {
                    setState(() {
                      _selectedLine = line;
                      _toController.text =
                          _selectedLine.route.split('→').last.trim();
                    });
                  },
                  itemBuilder: (context) {
                    return _lines
                        .map(
                          (l) => PopupMenuItem(
                            value: l,
                            child: Text('${l.id} - ${l.route}'),
                          ),
                        )
                        .toList();
                  },
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 18),
                    const SizedBox(width: 4),
                    Text(_selectedLine.frequency),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                Icon(Icons.directions_bus_rounded, size: 18),
                SizedBox(width: 4),
                Text('Temps estimé: 18 min'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: const [
                Icon(Icons.route_rounded, size: 18),
                SizedBox(width: 4),
                Text('Distance approximative: 6.5 km'),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LineDetailsScreen(line: _selectedLine),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('Détails'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


