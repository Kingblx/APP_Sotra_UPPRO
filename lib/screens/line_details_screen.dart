import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/bus_line.dart';
import '../widgets/google_map_widget.dart';
import '../services/directions_service.dart';
import 'tracking_screen.dart';

class LineDetailsScreen extends StatefulWidget {
  final BusLine line;

  const LineDetailsScreen({super.key, required this.line});

  @override
  State<LineDetailsScreen> createState() => _LineDetailsScreenState();
}

class _LineDetailsScreenState extends State<LineDetailsScreen> {
  List<LatLng> _routePoints = [];
  bool _loadingRoute = true;

  List<LatLng> get _polylinePoints =>
      widget.line.stops.map((s) => LatLng(s.lat, s.lng)).toList(growable: false);

  @override
  void initState() {
    super.initState();
    _fetchRoute();
  }

  Future<void> _fetchRoute() async {
    final route = await DirectionsService.getRoute(_polylinePoints);
    if (!mounted) return;
    setState(() {
      _routePoints = route.isNotEmpty ? route : _polylinePoints;
      _loadingRoute = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayPoints = _routePoints.isNotEmpty ? _routePoints : _polylinePoints;
    final center = displayPoints.isNotEmpty
        ? displayPoints.first
        : const LatLng(6.8206, -5.2767);

    final polyline = Polyline(
      polylineId: const PolylineId('route'),
      points: displayPoints,
      color: widget.line.color,
      width: 4,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Ligne ${widget.line.id}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TrackingScreen(line: widget.line),
            ),
          );
        },
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Suivre ce bus'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildInfoCard(context),
          const SizedBox(height: 12),
          _buildStopsCard(),
          const SizedBox(height: 12),
          _buildScheduleCard(context),
          const SizedBox(height: 12),
          _buildMiniMap(context, center, polyline, displayPoints),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'line-chip-${widget.line.id}',
                  child: Chip(
                    label: Text('Ligne ${widget.line.id}'),
                    backgroundColor: widget.line.color.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: widget.line.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.line.route,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 18),
                const SizedBox(width: 4),
                Text('Fréquence : ${widget.line.frequency}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopsCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Arrêts desservis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.line.stops.length,
              separatorBuilder: (_, __) => const Divider(height: 8),
              itemBuilder: (context, index) {
                final stop = widget.line.stops[index];
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: widget.line.color.withOpacity(0.12),
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: Colors.orange,
                    ),
                  ),
                  title: Text(stop.name),
                  subtitle: Text('Lat: ${stop.lat.toStringAsFixed(4)}, '
                      'Lng: ${stop.lng.toStringAsFixed(4)}'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Horaires',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            DataTable(
              columns: const [
                DataColumn(label: Text('Départ')),
                DataColumn(label: Text('Arrivée')),
                DataColumn(label: Text('Fréquence')),
              ],
              rows: [
                DataRow(
                  cells: [
                    const DataCell(Text('06:00')),
                    const DataCell(Text('06:30')),
                    DataCell(Text(widget.line.frequency)),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('07:00')),
                    const DataCell(Text('07:30')),
                    DataCell(Text(widget.line.frequency)),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('08:00')),
                    const DataCell(Text('08:30')),
                    DataCell(Text(widget.line.frequency)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniMap(
    BuildContext context,
    LatLng center,
    Polyline polyline,
    List<LatLng> displayPoints,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trajet sur la carte',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: _loadingRoute
                  ? const Center(child: CircularProgressIndicator())
                  : GoogleMapWidget(
                      center: center,
                      busStops: widget.line.stops,
                      polylines: [polyline],
                      initialZoom: 13.0,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}


