import 'package:flutter/material.dart';

import 'bus_stop.dart';

class BusLine {
  final String id;
  final String name;
  final String route;
  final Color color;
  final List<BusStop> stops;
  final String frequency;

  const BusLine({
    required this.id,
    required this.name,
    required this.route,
    required this.color,
    required this.stops,
    required this.frequency,
  });
}


