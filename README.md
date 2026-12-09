# RouteMandu

A cross-platform Flutter foundation for a transit route-planning app.

RouteMandu includes an original route-and-station brand symbol, responsive
Material 3 navigation, and Android, iOS, Linux, and web app icon assets.

## Run

```bash
flutter pub get
flutter run
```

## Kathmandu local transport data

The app includes 28 Kathmandu Valley bus and local-vehicle routes sourced from
the public RouteKhoji dataset:
https://routes.nepalwide.org/valley/

The dataset includes ordered stops and operator/vehicle metadata. Fare and
operating-time values are intentionally omitted until separately verified.
Route alignments can change; confirm with the transport operator before travel.

## Data model

- Routes have stable IDs, names, categories, operators, and vehicle types.
- Stops have stable IDs, display names, aliases, and optional coordinates.
- Each route records ordered stops and bidirectional or directional service.
- Fare ranges and operating hours are optional and remain unset until verified.
- Service status and the final verification date are stored explicitly.
