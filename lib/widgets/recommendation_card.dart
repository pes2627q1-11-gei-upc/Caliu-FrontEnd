import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/event_label_texts.dart';
import 'package:caliu/l10n/default_app_localizations.dart';
import 'package:caliu/l10n/localized_formats.dart';
import 'package:flutter/material.dart';

import '../data/event.dart';
import '../data/event_when.dart';
import '../data/favorites_controller.dart';
import '../theme/caliu_colors.dart';
import 'favorite_button.dart';

/// Card of a recommendation (H.U #8): image on top with the category
/// label and the favorites heart, and below the title and «when · where».
///
/// It is the same in the Home «Recomanacions» section (horizontal carousel)
/// and in the «Per a tu» tab (vertical list), so they look the same.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.event,
    required this.onTap,
    this.favorites,
    this.imageHeight = compactImageHeight,
    this.now,
  });

  final Event event;
  final VoidCallback onTap;

  /// By default, [FavoritesController.shared].
  final FavoritesController? favorites;

  final double imageHeight;

  /// For tests; by default, `DateTime.now()`.
  final DateTime? now;

  /// Image height in the Home carousel.
  static const compactImageHeight = 150.0;

  /// Image height when the card takes the full width.
  static const wideImageHeight = 180.0;

  static const radius = 20.0;

  /// Red text under the title: «when · where · distance».
  static String detailsLine(
    Event event,
    DateTime now, {
    AppLocalizations? strings,
  }) {
    strings ??= defaultAppLocalizations;
    final place = event.shortPlace;
    return [
      previewWhen(event, now, strings: strings),
      if (place.isNotEmpty) place,
      if (event.distanceMeters != null)
        localizedDistance(event.distanceMeters!, strings),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final category = event.categories.isNotEmpty
        ? eventLabel(event.categories.first, AppLocalizations.of(context))
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: CaliuColors.maroonDeep.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: Offset.zero,
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: imageHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    event.imageUrl != null
                        ? Image.network(
                            event.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const _ImagePlaceholder(),
                          )
                        : const _ImagePlaceholder(),
                    if (category != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 60,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: CategoryBadge(label: category),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: FavoriteButton(
                          event: event,
                          controller: favorites,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      localizeMessage(
                        AppLocalizations.of(context),
                        event.title,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CaliuColors.maroonDeep,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detailsLine(
                        event,
                        now ?? DateTime.now(),
                        strings: AppLocalizations.of(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CaliuColors.red,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded category label over the image (red or yellow).
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.label});

  final String label;

  static const _amber = Color(0xFFF7C33C);

  @override
  Widget build(BuildContext context) {
    // Alternates the two design colors in a stable way per category.
    final amber = label.codeUnits.fold<int>(0, (a, b) => a + b).isOdd;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: amber ? _amber : CaliuColors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: amber ? CaliuColors.maroonDeep : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: CaliuColors.maroon,
      child: Center(child: Icon(Icons.event, color: Colors.white54, size: 40)),
    );
  }
}
