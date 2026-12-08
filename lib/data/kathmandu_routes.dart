enum PublicTransportMode { bus, tempo }

class KathmanduRoute {
  const KathmanduRoute({
    required this.name,
    required this.mode,
    required this.stops,
    required this.approximateFareNpr,
    required this.approximateDuration,
  });

  final String name;
  final PublicTransportMode mode;
  final List<String> stops;
  final int approximateFareNpr;
  final String approximateDuration;

  String get modeLabel =>
      mode == PublicTransportMode.bus ? 'Local bus' : 'Tempo';

  bool serves(String origin, String destination) {
    final normalizedOrigin = origin.toLowered().trim();
    final normalizedDestination = destination.toLowered().trim();
    if (normalizedOrigin.isEmpty || normalizedDestination.isEmpty) {
      return false;
    }

    final originMatch = stops.any(
      (stop) => stop.toLowered().contains(normalizedOrigin),
    );
    final destinationMatch = stops.any(
      (stop) => stop.toLowered().contains(normalizedDestination),
    );
    return originMatch && destinationMatch;
  }
}

extension on String {
  String toLowered() => toLowerCase();
}

const kathmanduPublicRoutes = <KathmanduRoute>[
  KathmanduRoute(
    name: 'Kalanki - Koteshwor',
    mode: PublicTransportMode.bus,
    stops: ['Kalanki', 'Tripureshwor', 'Ratnapark', 'Baneshwor', 'Koteshwor'],
    approximateFareNpr: 35,
    approximateDuration: '45-60 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Lagankhel',
    mode: PublicTransportMode.bus,
    stops: ['Ratnapark', 'Maitighar', 'Balkhu', 'Satdobato', 'Lagankhel'],
    approximateFareNpr: 30,
    approximateDuration: '35-50 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Bhaktapur',
    mode: PublicTransportMode.bus,
    stops: [
      'Ratnapark',
      'Baneshwor',
      'Koteshwor',
      'Kaushaltar',
      'Suryabinayak',
      'Bhaktapur',
    ],
    approximateFareNpr: 50,
    approximateDuration: '60-90 min',
  ),
  KathmanduRoute(
    name: 'Gongabu - Ratnapark',
    mode: PublicTransportMode.tempo,
    stops: ['Gongabu', 'Samakhusi', 'Sorhakhutte', 'Lainchaur', 'Ratnapark'],
    approximateFareNpr: 25,
    approximateDuration: '25-40 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Koteshwor',
    mode: PublicTransportMode.tempo,
    stops: [
      'Ratnapark',
      'Maitighar',
      'Bijulibazar',
      'New Baneshwor',
      'Koteshwor',
    ],
    approximateFareNpr: 30,
    approximateDuration: '30-45 min',
  ),
  KathmanduRoute(
    name: 'Lagankhel - Gongabu',
    mode: PublicTransportMode.bus,
    stops: ['Lagankhel', 'Satdobato', 'Balkhu', 'Kalanki', 'Balaju', 'Gongabu'],
    approximateFareNpr: 45,
    approximateDuration: '60-75 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Budhanilkantha',
    mode: PublicTransportMode.bus,
    stops: [
      'Ratnapark',
      'Lainchaur',
      'Chabahil',
      'Maharajgunj',
      'Budhanilkantha',
    ],
    approximateFareNpr: 40,
    approximateDuration: '45-60 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Dakshinkali',
    mode: PublicTransportMode.bus,
    stops: ['Ratnapark', 'Tripureshwor', 'Balkhu', 'Chovar', 'Dakshinkali'],
    approximateFareNpr: 60,
    approximateDuration: '60-75 min',
  ),
  KathmanduRoute(
    name: 'Ratnapark - Sankhu',
    mode: PublicTransportMode.bus,
    stops: ['Ratnapark', 'Maitighar', 'Chabahil', 'Jorpati', 'Sankhu'],
    approximateFareNpr: 55,
    approximateDuration: '60-75 min',
  ),
  KathmanduRoute(
    name: 'Koteshwor - Kalanki',
    mode: PublicTransportMode.tempo,
    stops: ['Koteshwor', 'Baneshwor', 'Ratnapark', 'Kalanki'],
    approximateFareNpr: 35,
    approximateDuration: '45-60 min',
  ),
];
