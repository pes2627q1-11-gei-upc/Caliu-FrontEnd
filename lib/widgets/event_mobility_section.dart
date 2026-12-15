import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/event_mobility.dart';
import '../theme/caliu_colors.dart';

/// «Com arribar-hi» section of the detail (HU #239, tasks #349 and #350).
///
/// Requests nearby sustainable mobility (WayGo, through the backend). While
/// loading, if WayGo fails or if there is no point, it takes no space: the rest
/// of the detail works the same (RNF-08).
///
/// Outside Barcelona nothing is requested: the service is only available there,
/// and the detail explains it so the user does not think something is missing.
class EventMobilitySection extends StatefulWidget {
  const EventMobilitySection({
    super.key,
    required this.eventId,
    this.municipality,
    this.api,
  });

  final String eventId;

  /// Municipality of the event, to know whether it is inside the WayGo area.
  final String? municipality;

  /// By default, [EventMobilityApi] against the configured backend.
  final EventMobilityApi? api;

  @override
  State<EventMobilitySection> createState() => _EventMobilitySectionState();
}

class _EventMobilitySectionState extends State<EventMobilitySection> {
  EventMobility? _mobility;

  bool get _inArea => isMobilityArea(widget.municipality);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(EventMobilitySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventId != widget.eventId ||
        oldWidget.municipality != widget.municipality) {
      _mobility = null;
      _load();
    }
  }

  Future<void> _load() async {
    if (!_inArea) return;
    final eventId = widget.eventId;
    final mobility = await (widget.api ?? EventMobilityApi()).fetchForEvent(
      eventId,
    );
    if (!mounted || eventId != widget.eventId) return;
    setState(() => _mobility = mobility);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    if (!_inArea) {
      return Padding(
        key: const ValueKey('event-mobility-out-of-area'),
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MobilityHeading(strings.mobilityTitle),
            const SizedBox(height: 10),
            _MobilityLine(
              icon: Icons.info_outline,
              text: strings.mobilityOutOfArea,
            ),
          ],
        ),
      );
    }

    final mobility = _mobility;
    if (mobility == null) return const SizedBox.shrink();

    return Padding(
      key: const ValueKey('event-mobility-section'),
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MobilityHeading(strings.mobilityTitle),
          const SizedBox(height: 10),
          for (final line in mobilitySummaryLines(strings, mobility))
            _MobilityLine(icon: line.icon, text: line.text),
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

/// «COM ARRIBAR-HI» title of the section.
class _MobilityHeading extends StatelessWidget {
  const _MobilityHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: CaliuColors.maroon,
      ),
    );
  }
}

/// Text line with an icon, with the detail summary style.
class _MobilityLine extends StatelessWidget {
  const _MobilityLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: CaliuColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: CaliuColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Municipalities where WayGo offers mobility (the same scope as the backend).
const mobilityMunicipalities = {'barcelona'};

/// Whether the event is inside the area where there is mobility data. Compares
/// ignoring case and spaces, like the backend.
bool isMobilityArea(String? municipality) =>
    mobilityMunicipalities.contains((municipality ?? '').trim().toLowerCase());

/// A line of the detail summary, with its icon.
typedef MobilitySummaryLine = ({IconData icon, String text});

/// Summary for the detail: «2 estacions de bici a menys de 500 m», etc. If
/// there is nothing that close, it says how many points there are in the area.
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

/// «Mobilitat sostenible» screen: mini-map around the event and the
/// list of points sorted by distance, each one with its route.
class EventMobilityScreen extends StatelessWidget {
  const EventMobilityScreen({
    super.key,
    required this.mobility,
    this.showMap = true,
  });

  final EventMobility mobility;

  /// Widget tests can do without the map (there is no platform).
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
      // By index: two points without id at the same distance do not overwrite
      // each other.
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

/// Card of a mobility point with the Google Maps route button.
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
      // The device could not open the link.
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
