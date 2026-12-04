import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/event_mobility.dart';
import '../theme/caliu_colors.dart';

/// Secció «Com arribar-hi» de la fitxa (HU #239, tasques #349 i #350).
///
/// Demana la mobilitat sostenible propera (WayGo, a través del backend). Mentre
/// carrega, si WayGo falla o si no hi ha cap punt, no ocupa espai: la resta de
/// la fitxa funciona igual (RNF-08).
class EventMobilitySection extends StatefulWidget {
  const EventMobilitySection({super.key, required this.eventId, this.api});

  final String eventId;

  /// Per defecte, [EventMobilityApi] contra el backend configurat.
  final EventMobilityApi? api;

  @override
  State<EventMobilitySection> createState() => _EventMobilitySectionState();
}

class _EventMobilitySectionState extends State<EventMobilitySection> {
  EventMobility? _mobility;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(EventMobilitySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventId != widget.eventId) {
      _mobility = null;
      _load();
    }
  }

  Future<void> _load() async {
    final eventId = widget.eventId;
    final mobility = await (widget.api ?? EventMobilityApi()).fetchForEvent(
      eventId,
    );
    if (!mounted || eventId != widget.eventId) return;
    setState(() => _mobility = mobility);
  }

  @override
  Widget build(BuildContext context) {
    final mobility = _mobility;
    if (mobility == null) return const SizedBox.shrink();
    final strings = AppLocalizations.of(context);

    return Padding(
      key: const ValueKey('event-mobility-section'),
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.mobilityTitle,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: CaliuColors.maroon,
            ),
          ),
          const SizedBox(height: 10),
          for (final line in mobilitySummaryLines(strings, mobility))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(line.icon, size: 18, color: CaliuColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line.text,
                      style: const TextStyle(
                        fontSize: 14,
                        color: CaliuColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EventMobilityScreen(mobility: mobility),
                ),
              ),
              icon: const Icon(Icons.directions_bike),
              label: Text(strings.mobilityShow),
              style: OutlinedButton.styleFrom(
                foregroundColor: CaliuColors.red,
                side: const BorderSide(color: CaliuColors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una línia del resum de la fitxa, amb la seva icona.
typedef MobilitySummaryLine = ({IconData icon, String text});

/// Resum per a la fitxa: «2 estacions de bici a menys de 500 m», etc. Si no hi
/// ha res tan a prop, diu quants punts hi ha a la zona.
List<MobilitySummaryLine> mobilitySummaryLines(
  AppLocalizations strings,
  EventMobility mobility,
) {
  final summary = mobility.summary;
  if (summary.isEmpty) {
    return [
      (
        icon: Icons.near_me_outlined,
        text: strings.mobilityNearbyPoints(mobility.total),
      ),
    ];
  }
  return [
    if (summary.bikeStations > 0)
      (
        icon: Icons.pedal_bike,
        text: strings.mobilityBikeStationsWithin(
          summary.bikeStations,
          summary.withinMeters,
        ),
      ),
    if (summary.bikeStations > 0)
      (
        icon: Icons.local_parking,
        text: strings.mobilityFreeSlots(summary.freeSlots),
      ),
    if (summary.chargingPoints > 0)
      (
        icon: Icons.ev_station,
        text: strings.mobilityChargingPointsWithin(
          summary.chargingPoints,
          summary.withinMeters,
        ),
      ),
  ];
}

/// Pantalla «Mobilitat sostenible»: mini-mapa al voltant de l'esdeveniment i la
/// llista de punts ordenats per distància, cadascun amb la seva ruta.
class EventMobilityScreen extends StatelessWidget {
  const EventMobilityScreen({
    super.key,
    required this.mobility,
    this.showMap = true,
  });

  final EventMobility mobility;

  /// Els tests de widget poden prescindir del mapa (no hi ha plataforma).
  final bool showMap;

  static const _eventMarker = MarkerId('event');

  Set<Marker> _markers() {
    return {
      if (mobility.origin != null)
        Marker(
          markerId: _eventMarker,
          position: mobility.origin!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          zIndexInt: 1,
        ),
      // Per índex: dos punts sense id a la mateixa distància no es trepitgen.
      for (final (index, point) in mobility.points.indexed)
        if (point.position != null)
          Marker(
            markerId: MarkerId('mobility-$index'),
            position: point.position!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              point.isBikeStation
                  ? BitmapDescriptor.hueGreen
                  : BitmapDescriptor.hueAzure,
            ),
            infoWindow: InfoWindow(title: point.name),
          ),
    };
  }

  LatLng? get _center =>
      mobility.origin ??
      mobility.points
          .map((point) => point.position)
          .whereType<LatLng>()
          .firstOrNull;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final center = _center;

    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroon,
        foregroundColor: Colors.white,
        title: Text(strings.mobilityScreenTitle),
      ),
      body: Column(
        children: [
          if (showMap && center != null)
            SizedBox(
              key: const ValueKey('event-mobility-map'),
              height: 220,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(target: center, zoom: 15),
                markers: _markers(),
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
                zoomControlsEnabled: false,
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: mobility.points.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == mobility.points.length) {
                  return Text(
                    strings.mobilitySource,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CaliuColors.textMuted,
                    ),
                  );
                }
                return MobilityPointTile(point: mobility.points[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Targeta d'un punt de mobilitat amb el botó de ruta a Google Maps.
class MobilityPointTile extends StatelessWidget {
  const MobilityPointTile({super.key, required this.point});

  final MobilityPoint point;

  String _details(AppLocalizations strings) {
    if (point.isBikeStation) {
      return strings.mobilityBikeDetails(
        point.electricBikes,
        point.mechanicalBikes,
        point.freeSlots,
      );
    }
    return strings.mobilityChargerDetails(
      point.availableChargers,
      point.chargers,
    );
  }

  Future<void> _openRoute(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).eventRouteError;
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // El dispositiu no ha pogut obrir l'enllaç.
    }
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = point.name.isNotEmpty ? point.name : point.address;
    final kind = point.isBikeStation
        ? (point.system.isNotEmpty ? point.system : strings.mobilityBikeStation)
        : strings.mobilityChargingPoint;
    final mapsUrl = point.mapsUrl;

    return Card(
      margin: EdgeInsets.zero,
      color: CaliuColors.beigeCard,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            Icon(
              point.isBikeStation ? Icons.pedal_bike : Icons.ev_station,
              color: CaliuColors.maroon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CaliuColors.maroonDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$kind · ${strings.mobilityDistance(point.distanceMeters)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CaliuColors.textMuted,
                    ),
                  ),
                  Text(
                    _details(strings),
                    style: const TextStyle(
                      fontSize: 13,
                      color: CaliuColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (mapsUrl != null)
              TextButton.icon(
                onPressed: () => _openRoute(context, mapsUrl),
                icon: const Icon(Icons.directions, size: 18),
                label: Text(strings.mobilityRoute),
                style: TextButton.styleFrom(foregroundColor: CaliuColors.red),
              ),
          ],
        ),
      ),
    );
  }
}
