import 'dart:convert';

import 'package:flutter/services.dart';

enum PublicTransportMode { bus, tempo, localTransport, micro }

enum ServiceStatus { active, suspended, unverified }

class KathmanduStop {
  const KathmanduStop({
    required this.id,
    required this.name,
    this.aliases = const [],
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final List<String> aliases;
  final double? latitude;
  final double? longitude;

  factory KathmanduStop.fromJson(Map<String, dynamic> json) {
    return KathmanduStop(
      id: json['id'] as String,
      name: json['name'] as String,
      aliases: (json['aliases'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  bool matches(String query) {
    final normalizedQuery = query.toLowerCase().trim();
    if (normalizedQuery.isEmpty) return false;
    return name.toLowerCase().contains(normalizedQuery) ||
        aliases.any((alias) => alias.toLowerCase().contains(normalizedQuery));
  }
}

class FareRangeNpr {
  const FareRangeNpr({required this.minimum, required this.maximum});

  final int minimum;
  final int maximum;

  factory FareRangeNpr.fromJson(Map<String, dynamic> json) {
    return FareRangeNpr(
      minimum: json['minimum'] as int,
      maximum: json['maximum'] as int,
    );
  }
}

class OperatingHours {
  const OperatingHours({
    required this.firstDeparture,
    required this.lastDeparture,
  });

  final String firstDeparture;
  final String lastDeparture;

  factory OperatingHours.fromJson(Map<String, dynamic> json) {
    return OperatingHours(
      firstDeparture: json['firstDeparture'] as String,
      lastDeparture: json['lastDeparture'] as String,
    );
  }
}

class RouteDataSource {
  const RouteDataSource({required this.name, required this.url});

  final String name;
  final String url;
}

class KathmanduRoute {
  const KathmanduRoute({
    required this.id,
    required this.name,
    required this.mode,
    required this.category,
    required this.operators,
    required this.vehicleTypes,
    required this.orderedStops,
    required this.bidirectional,
    required this.fareRangeNpr,
    required this.operatingHours,
    required this.serviceStatus,
    required this.lastVerifiedAt,
    required this.source,
  });

  final String id;
  final String name;
  final PublicTransportMode mode;
  final String category;
  final List<String> operators;
  final List<String> vehicleTypes;
  final List<KathmanduStop> orderedStops;
  final bool bidirectional;
  final FareRangeNpr? fareRangeNpr;
  final OperatingHours? operatingHours;
  final ServiceStatus serviceStatus;
  final DateTime? lastVerifiedAt;
  final RouteDataSource source;

  List<String> get stops =>
      orderedStops.map((stop) => stop.name).toList(growable: false);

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
    final statusValue = json['serviceStatus'] as String? ?? 'unverified';
    final serviceStatus = switch (statusValue) {
      'active' => ServiceStatus.active,
      'suspended' => ServiceStatus.suspended,
      _ => ServiceStatus.unverified,
    };

    return KathmanduRoute(
      id: json['id'] as String,
      name: json['name'] as String,
      mode: mode,
      category: json['category'] as String? ?? 'valley',
      operators: (json['operators'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      vehicleTypes: vehicleTypes,
      orderedStops: (json['stops'] as List<dynamic>)
          .map((value) => KathmanduStop.fromJson(value as Map<String, dynamic>))
          .toList(),
      bidirectional: json['bidirectional'] as bool? ?? true,
      fareRangeNpr: json['fareRangeNpr'] is Map<String, dynamic>
          ? FareRangeNpr.fromJson(json['fareRangeNpr'] as Map<String, dynamic>)
          : null,
      operatingHours: json['operatingHours'] is Map<String, dynamic>
          ? OperatingHours.fromJson(
              json['operatingHours'] as Map<String, dynamic>,
            )
          : null,
      serviceStatus: serviceStatus,
      lastVerifiedAt: json['lastVerifiedAt'] is String
          ? DateTime.tryParse(json['lastVerifiedAt'] as String)
          : null,
      source: RouteDataSource(
        name: json['sourceName'] as String? ?? 'Unknown',
        url: json['sourceUrl'] as String? ?? '',
      ),
    );
  }

  bool serves(String origin, String destination) {
    final normalizedOrigin = origin.toLowerCase().trim();
    final normalizedDestination = destination.toLowerCase().trim();
    if (normalizedOrigin.isEmpty || normalizedDestination.isEmpty) {
      return false;
    }

    final originMatch = orderedStops.any(
      (stop) => stop.matches(normalizedOrigin),
    );
    final destinationMatch = orderedStops.any(
      (stop) => stop.matches(normalizedDestination),
    );
    return originMatch && destinationMatch;
  }
}

Future<List<KathmanduRoute>> loadKathmanduRoutes() async {
  final source = await rootBundle.loadString(
    'assets/data/kathmandu_valley_routes.json',
  );
  final document = jsonDecode(source) as Map<String, dynamic>;
  final decoded = document['routes'] as List<dynamic>;
  return decoded
      .map((value) => KathmanduRoute.fromJson(value as Map<String, dynamic>))
      .toList();
}
