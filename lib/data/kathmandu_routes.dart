import 'dart:convert';

import 'package:flutter/services.dart';

enum PublicTransportMode { bus, tempo, localTransport, micro }

class KathmanduRoute {
  const KathmanduRoute({
    required this.id,
    required this.name,
    required this.mode,
    required this.operators,
    required this.vehicleTypes,
    required this.stops,
    required this.bidirectional,
  });

  final String id;
  final String name;
  final PublicTransportMode mode;
  final List<String> operators;
  final List<String> vehicleTypes;
  final List<String> stops;
  final bool bidirectional;

  String get modeLabel {
    switch (mode) {
      case PublicTransportMode.bus:
        return 'Bus';
      case PublicTransportMode.tempo:
        return 'Safa tempo';
      case PublicTransportMode.localTransport:
        return 'Local transport';
      case PublicTransportMode.micro:
        return 'Micro';
    }
  }

  factory KathmanduRoute.fromJson(Map<String, dynamic> json) {
    final vehicleTypes = (json['vehicleTypes'] as List<dynamic>? ?? const [])
        .map((value) => value.toString())
        .toList();
    final joinedTypes = vehicleTypes.join(' ').toLowerCase();
    final mode = joinedTypes.contains('tempo')
        ? PublicTransportMode.tempo
        : joinedTypes.contains('micro')
        ? PublicTransportMode.micro
        : joinedTypes.contains('local')
        ? PublicTransportMode.localTransport
        : PublicTransportMode.bus;

    return KathmanduRoute(
      id: json['id'] as String,
      name: json['name'] as String,
      mode: mode,
      operators: (json['operators'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      vehicleTypes: vehicleTypes,
      stops: (json['stops'] as List<dynamic>)
          .map((value) => value.toString())
          .toList(),
      bidirectional: json['bidirectional'] as bool? ?? true,
    );
  }

  bool serves(String origin, String destination) {
    final normalizedOrigin = origin.toLowerCase().trim();
    final normalizedDestination = destination.toLowerCase().trim();
    if (normalizedOrigin.isEmpty || normalizedDestination.isEmpty) {
      return false;
    }

    final originMatch = stops.any(
      (stop) => stop.toLowerCase().contains(normalizedOrigin),
    );
    final destinationMatch = stops.any(
      (stop) => stop.toLowerCase().contains(normalizedDestination),
    );
    return originMatch && destinationMatch;
  }
}

Future<List<KathmanduRoute>> loadKathmanduRoutes() async {
  final source = await rootBundle.loadString(
    'assets/data/kathmandu_valley_routes.json',
  );
  final decoded = jsonDecode(source) as List<dynamic>;
  return decoded
      .map((value) => KathmanduRoute.fromJson(value as Map<String, dynamic>))
      .toList();
}
