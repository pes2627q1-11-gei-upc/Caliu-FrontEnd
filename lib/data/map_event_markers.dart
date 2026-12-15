import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'event.dart';

/// Prefix of the [ClusterManager] id (#114).
const String kEventClusterManagerIdPrefix = 'caliu-events';

/// From this zoom (inclusive) individual pins are shown.
/// The native ClusterManager does not expose `maxZoom`/`minClusterSize`;
/// without this clusters stay too long when zooming in on the map.
const double kStopClusteringZoom = 13.5;

/// Maximum map zoom (must match [MinMaxZoomPreference] in MapView).
const double kMapMaxZoom = 18;

/// Padding (px) when fitting a cluster's bounds (#115).
const double kClusterTapPaddingPx = 64;

/// Zoom increment if the cluster pins coincide (#115).
const double kClusterTapZoomStep = 2;

/// Minimum span for [LatLngBounds] to be usable with `newLatLngBounds`.
const double kClusterBoundsMinSpan = 1e-5;

ClusterManagerId eventClusterManagerId(int generation) =>
    ClusterManagerId('$kEventClusterManagerIdPrefix-$generation');

bool shouldClusterAtZoom(double zoom) => zoom < kStopClusteringZoom;

/// True if the cluster bounds cover a real area (not coinciding pins).
bool clusterBoundsAreUsable(LatLngBounds bounds) {
  final latSpan = (bounds.northeast.latitude - bounds.southwest.latitude).abs();
  final lngSpan = (bounds.northeast.longitude - bounds.southwest.longitude)
      .abs();
  return latSpan >= kClusterBoundsMinSpan || lngSpan >= kClusterBoundsMinSpan;
}

/// How to zoom the camera when tapping a cluster (#115).
///
/// With useful bounds → fit them. With coinciding coordinates → center and
/// raise the zoom. If already at maximum zoom and there is no span → do
/// nothing.
sealed class ClusterTapFocus {
  const ClusterTapFocus();
}

/// Fits all the cluster pins.
final class ClusterTapFitBounds extends ClusterTapFocus {
  const ClusterTapFitBounds({
    required this.bounds,
    this.paddingPx = kClusterTapPaddingPx,
  });

  final LatLngBounds bounds;
  final double paddingPx;
}

/// Centers and applies a specific zoom (coinciding pins).
final class ClusterTapZoomTo extends ClusterTapFocus {
  const ClusterTapZoomTo({required this.center, required this.zoom});

  final LatLng center;
  final double zoom;
}

/// No animation (e.g. already at maximum zoom with pins at the same point).
final class ClusterTapNoop extends ClusterTapFocus {
  const ClusterTapNoop();
}

/// Decides the camera focus from the SDK [Cluster] data.
ClusterTapFocus focusForClusterTap({
  required LatLngBounds bounds,
  required LatLng position,
  required double currentZoom,
  double maxZoom = kMapMaxZoom,
  double paddingPx = kClusterTapPaddingPx,
  double zoomStep = kClusterTapZoomStep,
}) {
  if (clusterBoundsAreUsable(bounds)) {
    return ClusterTapFitBounds(bounds: bounds, paddingPx: paddingPx);
  }
  // min (not clamp): if currentZoom > maxZoom due to camera decimals,
  // clamp(current, max) would throw ArgumentError.
  final nextZoom = math.min(currentZoom + zoomStep, maxZoom);
  if (nextZoom <= currentZoom + 0.05) {
    return const ClusterTapNoop();
  }
  return ClusterTapZoomTo(center: position, zoom: nextZoom);
}

/// Result of applying a pin load (markers + managers).
class EventMarkerSet {
  const EventMarkerSet({required this.markers, required this.clusterManagers});

  final Set<Marker> markers;
  final Set<ClusterManager> clusterManagers;
}

/// Builds markers (+ ClusterManager if [cluster] is true).
///
/// [onClusterTap]: zoom the camera into the group (#115). Android/iOS/web
/// (MarkerClusterer) expose the same callback with `bounds` + `position`.
/// Empty list → empty sets (removes the manager; avoids a ghost cluster).
EventMarkerSet buildEventMarkerSet(
  Iterable<Event> events, {
  BitmapDescriptor Function(Event event)? iconForEvent,
  String? selectedEventId,
  required int clusterGeneration,
  required bool cluster,
  required void Function(Event event) onTap,
  void Function(Cluster cluster)? onClusterTap,
}) {
  final withLocation = events.where((event) => event.hasLocation).toList();
  if (withLocation.isEmpty) {
    return const EventMarkerSet(markers: {}, clusterManagers: {});
  }

  final managerId = eventClusterManagerId(clusterGeneration);
  return EventMarkerSet(
    clusterManagers: cluster
        ? {
            ClusterManager(
              clusterManagerId: managerId,
              onClusterTap: onClusterTap,
            ),
          }
        : const {},
    markers: withLocation
        .map(
          (event) => Marker(
            markerId: MarkerId(event.id),
            position: event.location!,
            clusterManagerId: cluster ? managerId : null,
            infoWindow: InfoWindow.noText,
            icon: iconForEvent?.call(event) ?? BitmapDescriptor.defaultMarker,
            anchor: const Offset(0.5, 0.5),
            zIndexInt: event.id == selectedEventId ? 1 : 0,
            onTap: () => onTap(event),
          ),
        )
        .toSet(),
  );
}

/// Indexes only events with coordinates (those that can be pins).
Map<String, Event> indexEventsWithLocation(Iterable<Event> events) {
  return {
    for (final event in events.where((e) => e.hasLocation)) event.id: event,
  };
}

/// After a reload: keeps the preview only if the event
/// is still present; otherwise, clears it.
Event? selectionAfterReload(Event? selected, Map<String, Event> byId) {
  if (selected == null) return null;
  return byId[selected.id];
}
