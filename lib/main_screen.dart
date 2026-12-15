import 'package:flutter/material.dart';
import 'package:caliu/l10n/app_localizations.dart';

import 'chat_screen.dart';
import 'map_view.dart';
import 'data/preferred_radius.dart';
import 'data/search_radius.dart';
import 'data/warnings_controller.dart';
import 'profile_screen.dart';
import 'recommendations_screen.dart';
import 'search_screen.dart';
import 'widgets/home_recommendations.dart';
import 'widgets/pending_warnings.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.preferredRadius, this.warnings});

  /// Preferences radius used by default by the map and the search
  /// (H.U #9, task #125). By default, [PreferredRadius.shared].
  final PreferredRadius? preferredRadius;

  /// Pending moderation warnings (task #327). By default,
  /// [WarningsController.shared].
  final WarningsController? warnings;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _profileTabIndex = 3;
  static const Color _barColor = Color(0xFF2B0A0D);
  static const Color _selectedColor = Color(0xFFF2A33A);
  static const Color _inactiveColor = Color(0xFFE5D5C5);
  static const Color _indicatorColor = Color(0x40F2A33A);

  int _selectedIndex = 0;
  final _radius = SearchRadius();
  late final VoidCallback _unbindPreferredRadius;

  @override
  void initState() {
    super.initState();
    _unbindPreferredRadius = bindPreferredRadius(
      widget.preferredRadius ?? PreferredRadius.shared,
      _radius,
    );
  }

  @override
  void dispose() {
    _unbindPreferredRadius();
    _radius.dispose();
    super.dispose();
  }

  // MapView receives whether it is the visible tab: outside it, it must not
  // intercept the back button (#44). The IndexedStack keeps the state of each
  // screen.
  List<Widget> get _screens => [
    // Home: the search with the recommendations on top (only here, not in the
    // search opened from the map). «Veure tot» goes to «Per a tu».
    SearchScreen(
      radius: _radius,
      onOpenProfile: () => setState(() => _selectedIndex = _profileTabIndex),
      homeHeader: HomeRecommendations(
        isActive: _selectedIndex == 0,
        onSeeAll: () => setState(() => _selectedIndex = 1),
      ),
    ),
    // H.U #8: recommendations. They reload when returning.
    RecommendationsScreen(isActive: _selectedIndex == 1),
    MapView(
      isActive: _selectedIndex == 2,
      radius: _radius,
      requestPermissionOnStart: false,
    ),
    // Issue #360: when returning it checks the session (maybe started from the
    // Chat or from «Per a tu»).
    // Task #309: after deleting the account, it goes back to Home.
    ProfileScreen(
      isActive: _selectedIndex == _profileTabIndex,
      onAccountDeleted: () => setState(() => _selectedIndex = 0),
    ),
    // H.U #11: assistant. `isActive` makes it check the session when returning.
    ChatScreen(isActive: _selectedIndex == 4),
  ];

  static const List<IconData> _outlinedIcons = [
    Icons.home_outlined,
    Icons.star_outline,
    Icons.location_on_outlined,
    Icons.person_outline,
    Icons.chat_bubble_outline,
  ];
  static const List<IconData> _selectedIcons = [
    Icons.home,
    Icons.star,
    Icons.location_on,
    Icons.person,
    Icons.chat_bubble,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.navHome,
      AppLocalizations.of(context).navForYou,
      l10n.navMap,
      l10n.navProfile,
      l10n.navChat,
    ];

    return PendingWarnings(
      controller: widget.warnings,
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _screens),
        bottomNavigationBar: Container(
          color: _barColor,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 5, 8, 3),
              child: Row(
                children: List<Widget>.generate(labels.length, (index) {
                  final selected = index == _selectedIndex;
                  final color = selected ? _selectedColor : _inactiveColor;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: labels[index],
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _selectedIndex = index),
                        child: SizedBox(
                          height: 52,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 32,
                                height: 25,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? _indicatorColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  selected
                                      ? _selectedIcons[index]
                                      : _outlinedIcons[index],
                                  size: 19,
                                  color: color.withValues(
                                    alpha: selected ? 1 : 0.88,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                labels[index],
                                style: TextStyle(
                                  color: color.withValues(
                                    alpha: selected ? 1 : 0.88,
                                  ),
                                  fontSize: 10,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
