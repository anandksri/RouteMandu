import 'package:flutter/material.dart';

import 'data/kathmandu_routes.dart';

void main() {
  runApp(const RouteManduApp());
}

class RouteManduApp extends StatelessWidget {
  const RouteManduApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF102A56);
    const blue = Color(0xFF2474FF);

    return MaterialApp(
      title: 'RouteMandu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          onPrimary: Colors.white,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: navy,
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
          titleLarge: TextStyle(
            color: navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const _pages = <Widget>[
    RouteHome(),
    ExplorePage(),
    TripsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        height: 74,
        elevation: 8,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAF1FF),
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.alt_route_outlined),
            selectedIcon: Icon(Icons.alt_route),
            label: 'Routes',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class RouteHome extends StatefulWidget {
  const RouteHome({super.key});

  @override
  State<RouteHome> createState() => _RouteHomeState();
}

class _RouteHomeState extends State<RouteHome> {
  final _originController = TextEditingController(text: 'My location');
  final _destinationController = TextEditingController();
  List<KathmanduRoute> _matches = const [];
  List<KathmanduRoute> _routes = const [];
  bool _searched = false;
  bool _loadingRoutes = true;

  @override
  void initState() {
    super.initState();
    _loadRoutes();
  }

  Future<void> _loadRoutes() async {
    final routes = await loadKathmanduRoutes();
    if (!mounted) return;
    setState(() {
      _routes = routes;
      _loadingRoutes = false;
    });
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _findRoutes() {
    final destination = _destinationController.text.trim();
    final origin = _originController.text == 'My location'
        ? ''
        : _originController.text.trim();

    setState(() {
      _searched = true;
      if (_loadingRoutes) {
        _matches = const [];
      } else if (destination.isEmpty) {
        _matches = const [];
      } else if (origin.isEmpty) {
        _matches = _routes
            .where(
              (route) => route.stops.any(
                (stop) =>
                    stop.toLowerCase().contains(destination.toLowerCase()),
              ),
            )
            .toList();
      } else {
        _matches = _routes
            .where((route) => route.serves(origin, destination))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const AppHeader(),
        const SizedBox(height: 26),
        Text(
          'Where do you want\nto go?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        JourneyCard(
          originController: _originController,
          destinationController: _destinationController,
          onFindRoutes: _findRoutes,
        ),
        if (_searched) ...[
          const SizedBox(height: 18),
          RouteResults(matches: _matches),
        ],
        const SizedBox(height: 18),
        const StatusCard(),
        const SizedBox(height: 24),
        Text('Quick actions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: QuickAction(
                icon: Icons.near_me_rounded,
                label: 'Nearby',
                color: Color(0xFF2474FF),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: QuickAction(
                icon: Icons.route_rounded,
                label: 'Lines',
                color: Color(0xFF7655CC),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: QuickAction(
                icon: Icons.payments_rounded,
                label: 'Fares',
                color: Color(0xFFF29F44),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            'assets/routemandu_logo.png',
            width: 44,
            height: 44,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RouteMandu',
                style: TextStyle(
                  color: Color(0xFF102A56),
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Plan your journey',
                style: TextStyle(
                  color: Color(0xFF748198),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFE8EDF5)),
          ),
          child: IconButton(
            onPressed: () {},
            tooltip: 'Notifications',
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF102A56),
            ),
          ),
        ),
      ],
    );
  }
}

class JourneyCard extends StatelessWidget {
  const JourneyCard({
    required this.originController,
    required this.destinationController,
    required this.onFindRoutes,
    super.key,
  });

  final TextEditingController originController;
  final TextEditingController destinationController;
  final VoidCallback onFindRoutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 20,
            offset: Offset(0, 8),
            color: Color(0x120F172A),
          ),
        ],
      ),
      child: Column(
        children: [
          LocationField(
            controller: originController,
            icon: Icons.my_location_rounded,
            iconColor: const Color(0xFF2474FF),
            label: 'Starting point',
          ),
          const Padding(
            padding: EdgeInsets.only(left: 15),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Color(0xFFD7DEEA), width: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          LocationField(
            controller: destinationController,
            icon: Icons.location_on_rounded,
            iconColor: const Color(0xFFE04F67),
            label: 'Destination',
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: const Color(0xFF2474FF),
              ),
              onPressed: onFindRoutes,
              icon: const Icon(Icons.search_rounded),
              label: const Text(
                'Find routes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LocationField extends StatelessWidget {
  const LocationField({
    required this.controller,
    required this.icon,
    required this.iconColor,
    required this.label,
    super.key,
  });

  final TextEditingController controller;
  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF748198),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Choose a stop',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF102A56),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFABB4C3)),
        ],
      ),
    );
  }
}

class RouteResults extends StatelessWidget {
  const RouteResults({required this.matches, super.key});

  final List<KathmanduRoute> matches;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8EDF5)),
        ),
        child: const Text(
          'No listed route matches that search yet.',
          style: TextStyle(
            color: Color(0xFF748198),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${matches.length} route${matches.length == 1 ? '' : 's'} found',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        ...matches.map(
          (route) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8EDF5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: route.mode == PublicTransportMode.tempo
                          ? const Color(0xFFFCECF0)
                          : const Color(0xFFEAF1FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      route.mode == PublicTransportMode.tempo
                          ? Icons.electric_rickshaw_rounded
                          : route.mode == PublicTransportMode.micro
                          ? Icons.airport_shuttle_rounded
                          : Icons.directions_bus_rounded,
                      color: route.mode == PublicTransportMode.tempo
                          ? const Color(0xFFE04F67)
                          : const Color(0xFF2474FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          route.name,
                          style: const TextStyle(
                            color: Color(0xFF102A56),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${route.modeLabel}  •  ${route.operators.isEmpty ? 'Operator not listed' : route.operators.join(', ')}',
                          style: const TextStyle(
                            color: Color(0xFF748198),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Text(
          'Source: RouteKhoji. Routes and stops may change; confirm with the operator.',
          style: TextStyle(
            color: Color(0xFF748198),
            fontSize: 11,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD3EADC)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Color(0xFF16834B)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Network operating normally',
                  style: TextStyle(
                    color: Color(0xFF163F2B),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'No major service updates',
                  style: TextStyle(color: Color(0xFF557063), fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: Color(0xFF557063)),
        ],
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF102A56),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BrandPlaceholder(
      title: 'Explore',
      subtitle: 'Discover stations and lines around you',
      icon: Icons.map_rounded,
    );
  }
}

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BrandPlaceholder(
      title: 'My trips',
      subtitle: 'Saved routes and recent journeys',
      icon: Icons.confirmation_number_rounded,
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BrandPlaceholder(
      title: 'Profile',
      subtitle: 'Preferences and account settings',
      icon: Icons.person_rounded,
    );
  }
}

class BrandPlaceholder extends StatelessWidget {
  const BrandPlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'assets/routemandu_logo.png',
                width: 72,
                height: 72,
              ),
            ),
            const SizedBox(height: 18),
            Icon(icon, size: 34, color: const Color(0xFF2474FF)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF102A56),
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF748198)),
            ),
          ],
        ),
      ),
    );
  }
}
