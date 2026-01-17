import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/bus.dart';
import '../models/bus_stop.dart';

/// Widget Google Maps personnalisé pour l'application SOTRA
/// 
/// Ce widget affiche :
/// - La position GPS de l'utilisateur
/// - Les positions des bus (simulées pour l'instant)
/// - Les marqueurs des arrêts de bus
/// 
/// Architecture prête pour intégration backend :
/// - Les données peuvent être passées en paramètres
/// - Facilement extensible pour recevoir des données depuis une API
class GoogleMapWidget extends StatefulWidget {
  /// Position centrale de la carte
  final LatLng center;
  
  /// Position GPS de l'utilisateur (optionnelle)
  final LatLng? userPosition;
  
  /// Liste des bus à afficher sur la carte
  final List<Bus> buses;
  
  /// Liste des arrêts de bus à afficher
  final List<BusStop> busStops;
  
  /// Polylines à afficher (pour les trajets)
  final List<Polyline>? polylines;
  
  /// Callback appelé quand la carte est prête
  final Function(GoogleMapController)? onMapCreated;
  
  /// Niveau de zoom initial
  final double initialZoom;

  const GoogleMapWidget({
    super.key,
    required this.center,
    this.userPosition,
    this.buses = const [],
    this.busStops = const [],
    this.polylines,
    this.onMapCreated,
    this.initialZoom = 14.0,
  });

  @override
  State<GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends State<GoogleMapWidget> {
  bool _mapCreated = false;
  BitmapDescriptor? _busIcon;

  @override
  void initState() {
    super.initState();
    _createBusIcon();
  }

  /// Crée un marqueur personnalisé avec l'emoji 🚍 pour les bus
  Future<void> _createBusIcon() async {
    const String emoji = '🚍';
    const double size = 60.0;
    
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    
    // Fond circulaire blanc avec bordure
    final Paint backgroundPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final Paint borderPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    
    final double radius = size / 2 - 2;
    final Offset center = Offset(size / 2, size / 2);
    
    // Dessiner l'ombre
    canvas.drawCircle(
      Offset(center.dx, center.dy + 2),
      radius,
      shadowPaint,
    );
    
    // Dessiner le fond blanc
    canvas.drawCircle(center, radius, backgroundPaint);
    
    // Dessiner la bordure
    canvas.drawCircle(center, radius, borderPaint);
    
    // Dessiner l'emoji (sans spécifier de fontFamily pour utiliser la police par défaut)
    final textPainter = TextPainter(
      text: TextSpan(
        text: emoji,
        style: TextStyle(
          fontSize: size * 0.55,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
    
    final ui.Picture picture = pictureRecorder.endRecording();
    final ui.Image image = await picture.toImage(size.toInt(), size.toInt());
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();
    
    if (mounted) {
      setState(() {
        _busIcon = BitmapDescriptor.fromBytes(uint8List);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = _buildMarkers();
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.center,
              zoom: widget.initialZoom,
            ),
            myLocationEnabled: widget.userPosition != null,
            myLocationButtonEnabled: widget.userPosition != null,
            mapType: MapType.normal,
            markers: markers,
            polylines: widget.polylines != null ? Set<Polyline>.from(widget.polylines!) : {},
            onMapCreated: (controller) {
              setState(() {
                _mapCreated = true;
              });
              // Ajuster la caméra pour voir tous les marqueurs si nécessaire
              if (markers.isNotEmpty) {
                Future.delayed(const Duration(milliseconds: 500), () {
                  _fitBounds(controller, markers);
                });
              }
              widget.onMapCreated?.call(controller);
            },
            onCameraMoveStarted: () {
              // La carte est interactive, donc elle fonctionne
            },
            zoomControlsEnabled: true,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            rotateGesturesEnabled: true,
            compassEnabled: true,
            mapToolbarEnabled: false,
            liteModeEnabled: false,
            // Forcer le chargement des tuiles
            trafficEnabled: false,
            buildingsEnabled: true,
          ),
          // Indicateur de chargement
          if (!_mapCreated)
            Container(
              color: Colors.grey[100],
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Chargement de la carte...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Ajuste la caméra pour afficher tous les marqueurs
  void _fitBounds(GoogleMapController controller, Set<Marker> markers) {
    if (markers.isEmpty) return;
    
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (final marker in markers) {
      minLat = minLat < marker.position.latitude ? minLat : marker.position.latitude;
      maxLat = maxLat > marker.position.latitude ? maxLat : marker.position.latitude;
      minLng = minLng < marker.position.longitude ? minLng : marker.position.longitude;
      maxLng = maxLng > marker.position.longitude ? maxLng : marker.position.longitude;
    }

    // Ajouter un padding
    final padding = 0.01;
    minLat -= padding;
    maxLat += padding;
    minLng -= padding;
    maxLng += padding;

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        100.0, // padding en pixels
      ),
    );
  }

  /// Construit les marqueurs pour la carte
  /// 
  /// - Marqueur bleu pour la position de l'utilisateur
  /// - Marqueurs verts pour les bus (avec numéro de ligne)
  /// - Marqueurs orange pour les arrêts de bus
  Set<Marker> _buildMarkers() {
    final Set<Marker> markers = {};

    // Marqueur de la position utilisateur
    if (widget.userPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_position'),
          position: widget.userPosition!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue,
          ),
          infoWindow: const InfoWindow(
            title: 'Ma position',
            snippet: 'Position GPS actuelle',
          ),
        ),
      );
    }

    // Marqueurs des bus
    for (final bus in widget.buses) {
      markers.add(
        Marker(
          markerId: MarkerId('bus_${bus.id}'),
          position: LatLng(bus.latitude, bus.longitude),
          icon: _busIcon ?? BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(
            title: 'Bus Ligne ${bus.lineId}',
            snippet: 'Chauffeur: ${bus.driverName}',
          ),
        ),
      );
    }

    // Marqueurs des arrêts de bus
    for (final stop in widget.busStops) {
      markers.add(
        Marker(
          markerId: MarkerId('stop_${stop.id}'),
          position: LatLng(stop.lat, stop.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(
            title: stop.name,
            snippet: 'Arrêt de bus',
          ),
        ),
      );
    }

    return markers;
  }
}

