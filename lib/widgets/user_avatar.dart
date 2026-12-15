import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../data/users_api.dart';
import '../public_profile_screen.dart';
import '../theme/caliu_colors.dart';

/// Photo of a user. Tapping it opens their public profile (H.U #60).
///
/// It can be used wherever other users appear (event groups,
/// follower lists…). If there is no photo, it shows the initial of the nick.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.username,
    this.avatarUrl,
    this.radius = 20,
    this.openProfileOnTap = true,
    this.api,
  });

  final String username;
  final String? avatarUrl;
  final double radius;

  /// If true, tapping the avatar opens [PublicProfileScreen].
  final bool openProfileOnTap;

  /// For tests; passed to the public profile screen.
  final UsersApi? api;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    final initial = username.trim().isEmpty
        ? '?'
        : username.trim()[0].toUpperCase();
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: CaliuColors.maroon,
      foregroundColor: Colors.white,
      foregroundImage: url != null ? NetworkImage(url) : null,
      onForegroundImageError: url != null ? (_, _) {} : null,
      child: Text(
        initial,
        style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w700),
      ),
    );
    if (!openProfileOnTap) return avatar;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context).publicViewProfile(username),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PublicProfileScreen(
              username: username,
              initialUser: PublicUser(
                id: '',
                username: username,
                avatarUrl: avatarUrl,
              ),
              api: api,
            ),
          ),
        ),
        child: avatar,
      ),
    );
  }
}
